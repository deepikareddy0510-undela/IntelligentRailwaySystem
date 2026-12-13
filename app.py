
import mysql.connector
import os
from dotenv import load_dotenv

load_dotenv()

from flask import Flask, request, jsonify

from datetime import date, datetime, time, timedelta
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__)




def get_db_connection():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME", "railway_management")
    )


@app.route("/")
def home():
    return "Intelligent Railway Reservation & Route Management System - Backend is Running!"


@app.route("/signup", methods=["POST"])
def signup():
    data = request.get_json(silent=True) or {}

    name = data.get("name", "").strip()
    email = data.get("email", "").strip().lower()
    phone = data.get("phone", "").strip() or None
    password = data.get("password", "")

    if not name or not email or not password:
        return jsonify({
            "success": False,
            "message": "Name, email and password are required."
        }), 400

    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor()

        hashed_password = generate_password_hash(password)

        cursor.execute(
            """
            INSERT INTO users (name, email, phone, password)
            VALUES (%s, %s, %s, %s)
            """,
            (name, email, phone, hashed_password)
        )
        connection.commit()

        return jsonify({
            "success": True,
            "message": "Account created successfully!"
        }), 201

    except mysql.connector.IntegrityError:
        if connection and connection.is_connected():
            connection.rollback()
        return jsonify({
            "success": False,
            "message": "This email may already be registered."
        }), 409

    except mysql.connector.Error:
        if connection and connection.is_connected():
            connection.rollback()
        app.logger.exception("Signup database error")
        return jsonify({
            "success": False,
            "message": "Database error occurred."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()


@app.route("/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or {}

    email = data.get("email", "").strip().lower()
    password = data.get("password", "")

    if not email or not password:
        return jsonify({
            "success": False,
            "message": "Email and password are required."
        }), 400

    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute(
            """
            SELECT user_id, name, email, password
            FROM users
            WHERE email = %s
            """,
            (email,)
        )
        user = cursor.fetchone()

        if not user:
            return jsonify({
                "success": False,
                "message": "Invalid email or password."
            }), 401

        stored_password = user["password"]

        # Support accounts created before password hashing was added.
        if stored_password.startswith(("scrypt:", "pbkdf2:")):
            valid_password = check_password_hash(
                stored_password, password
            )
        else:
            valid_password = stored_password == password

            # Upgrade legacy plain-text password after successful login.
            if valid_password:
                cursor.execute(
                    "UPDATE users SET password = %s WHERE user_id = %s",
                    (generate_password_hash(password), user["user_id"])
                )
                connection.commit()

        if not valid_password:
            return jsonify({
                "success": False,
                "message": "Invalid email or password."
            }), 401

        return jsonify({
            "success": True,
            "message": "Login successful!",
            "user": {
                "user_id": user["user_id"],
                "name": user["name"],
                "email": user["email"]
            }
        }), 200

    except mysql.connector.Error:
        app.logger.exception("Login database error")
        return jsonify({
            "success": False,
            "message": "Database error occurred."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()


@app.route("/trains", methods=["GET"])
def get_trains():
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT train_id, train_number, train_name,
                   train_type, total_seats
            FROM trains
            ORDER BY train_id
        """)

        trains = cursor.fetchall()

        return jsonify({
            "success": True,
            "count": len(trains),
            "trains": trains
        }), 200

    except mysql.connector.Error:
        app.logger.exception("Train search failed")
        return jsonify({
            "success": False,
            "message": "Unable to retrieve trains."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()


@app.route("/routes", methods=["GET"])
def get_routes():
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT
                r.route_id,
                s.station_name AS source_station,
                d.station_name AS destination_station,
                r.distance_km
            FROM routes r
            JOIN stations s
                ON r.source_station_id = s.station_id
            JOIN stations d
                ON r.destination_station_id = d.station_id
            ORDER BY r.route_id
        """)

        routes = cursor.fetchall()

        return jsonify({
            "success": True,
            "count": len(routes),
            "routes": routes
        }), 200

    except mysql.connector.Error:
        app.logger.exception("Route retrieval failed")
        return jsonify({
            "success": False,
            "message": "Unable to retrieve routes."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()



@app.route("/schedules", methods=["GET"])
def get_schedules():
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT
                sc.schedule_id,
                t.train_number,
                t.train_name,
                s.station_name AS source_station,
                d.station_name AS destination_station,
                sc.travel_date,
                sc.departure_time,
                sc.arrival_time
            FROM schedules sc
            JOIN trains t ON sc.train_id = t.train_id
            JOIN routes r ON sc.route_id = r.route_id
            JOIN stations s ON r.source_station_id = s.station_id
            JOIN stations d ON r.destination_station_id = d.station_id
            ORDER BY sc.travel_date
        """)

        schedules = cursor.fetchall()

        for schedule in schedules:
            for key, value in schedule.items():
                if isinstance(value, timedelta):
                    total_seconds = int(value.total_seconds())
                    hours, remainder = divmod(total_seconds, 3600)
                    minutes, seconds = divmod(remainder, 60)

                    schedule[key] = (
                        f"{hours:02d}:{minutes:02d}:{seconds:02d}"
                    )

                elif isinstance(value, (datetime, date, time)):
                    schedule[key] = value.isoformat()

        return jsonify({
            "success": True,
            "count": len(schedules),
            "schedules": schedules
        }), 200

    except mysql.connector.Error:
        app.logger.exception("Schedule retrieval failed")
        return jsonify({
            "success": False,
            "message": "Unable to retrieve schedules."
        }), 500

    finally:
        if cursor:
            cursor.close()

        if connection and connection.is_connected():
            connection.close()


 
@app.route("/book-ticket", methods=["POST"])
def book_ticket():
    data = request.get_json(silent=True) or {}

    user_id = data.get("user_id")
    schedule_id = data.get("schedule_id")
    total_amount = data.get("total_amount")

    if not user_id or not schedule_id or total_amount is None:
        return jsonify({
            "success": False,
            "message": "user_id, schedule_id and total_amount are required."
        }), 400

    try:
        amount = float(total_amount)
        if amount <= 0:
            raise ValueError()
    except (ValueError, TypeError):
        return jsonify({
            "success": False,
            "message": "total_amount must be a positive number."
        }), 400

    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor()

        cursor.execute(
            "SELECT user_id FROM users WHERE user_id = %s",
            (user_id,)
        )
        if not cursor.fetchone():
            return jsonify({
                "success": False,
                "message": "User not found."
            }), 404

        cursor.execute(
            "SELECT schedule_id FROM schedules WHERE schedule_id = %s",
            (schedule_id,)
        )
        if not cursor.fetchone():
            return jsonify({
                "success": False,
                "message": "Schedule not found."
            }), 404

        cursor.execute(
            """
            INSERT INTO bookings (user_id, schedule_id, total_amount, status)
            VALUES (%s, %s, %s, %s)
            """,
            (user_id, schedule_id, amount, "CONFIRMED")
        )

        booking_id = cursor.lastrowid
        connection.commit()

        return jsonify({
            "success": True,
            "message": "Ticket booked successfully!",
            "booking_id": booking_id
        }), 201

    except mysql.connector.Error:
        if connection and connection.is_connected():
            connection.rollback()
        app.logger.exception("Booking failed")
        return jsonify({
            "success": False,
            "message": "Unable to create booking."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()


@app.route("/my-bookings/<int:user_id>", methods=["GET"])
def my_bookings(user_id):
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT
                b.booking_id,
                b.user_id,
                b.schedule_id,
                b.total_amount,
                b.status
            FROM bookings b
            WHERE b.user_id = %s
            ORDER BY b.booking_id DESC
        """, (user_id,))

        bookings = cursor.fetchall()

        return jsonify({
            "success": True,
            "count": len(bookings),
            "bookings": bookings
        })

    except mysql.connector.Error:
        app.logger.exception("Could not retrieve bookings")
        return jsonify({
            "success": False,
            "message": "Unable to retrieve bookings."
        }), 500

    finally:
        if cursor:
            cursor.close()
        if connection and connection.is_connected():
            connection.close()

if __name__ == "__main__":
    app.run(debug=True, port=5000)
