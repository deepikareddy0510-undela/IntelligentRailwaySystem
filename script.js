// ========================================
// RailConnect - Main JavaScript
// Intelligent Railway Reservation System
// ========================================

document.addEventListener("DOMContentLoaded", function () {

    console.log("RailConnect JavaScript loaded successfully.");

    // ----------------------------------------
    // Mobile navigation
    // ----------------------------------------

    const menuButton = document.getElementById("menuButton");
    const navigation = document.getElementById("navigation");

    if (menuButton && navigation) {
        menuButton.addEventListener("click", function () {
            navigation.classList.toggle("active");
        });
    }


    // ----------------------------------------
    // Close mobile navigation after clicking
    // ----------------------------------------

    const navigationLinks = document.querySelectorAll("nav a");

    navigationLinks.forEach(function (link) {

        link.addEventListener("click", function () {

            if (navigation) {
                navigation.classList.remove("active");
            }

        });

    });


    // ----------------------------------------
    // Set active navigation link
    // ----------------------------------------

    const currentPage =
        window.location.pathname.split("/").pop();

    navigationLinks.forEach(function (link) {

        const linkPage =
            link.getAttribute("href");

        if (linkPage === currentPage) {
            link.classList.add("active");
        }

    });

});


// ========================================
// Login
// ========================================

function openLogin() {

    const loginModal =
        document.getElementById("loginModal");

    if (loginModal) {
        loginModal.style.display = "flex";
    }

}


function closeLogin() {

    const loginModal =
        document.getElementById("loginModal");

    if (loginModal) {
        loginModal.style.display = "none";
    }

}


// ========================================
// Signup
// ========================================

function openSignup() {

    const signupModal =
        document.getElementById("signupModal");

    if (signupModal) {
        signupModal.style.display = "flex";
    }

}


function closeSignup() {

    const signupModal =
        document.getElementById("signupModal");

    if (signupModal) {
        signupModal.style.display = "none";
    }

}


// ========================================
// Switch Login / Signup
// ========================================

function switchToLogin() {

    closeSignup();
    openLogin();

}


function switchToSignup() {

    closeLogin();
    openSignup();

}


// ========================================
// Logout
// ========================================

function logoutUser() {

    localStorage.removeItem("railconnectUser");

    alert("You have been logged out.");

    window.location.href = "login.html";

}


// ========================================
// Check Login Status
// ========================================

function checkLoginStatus() {

    const user =
        localStorage.getItem("railconnectUser");

    return user !== null;

}


// ========================================
// Get Logged-in Username
// ========================================

function getLoggedInUser() {

    return localStorage.getItem("railconnectUser");

}


// ========================================
// Close modal when clicking outside
// ========================================

window.addEventListener("click", function (event) {

    const loginModal =
        document.getElementById("loginModal");

    const signupModal =
        document.getElementById("signupModal");


    if (loginModal && event.target === loginModal) {
        closeLogin();
    }


    if (signupModal && event.target === signupModal) {
        closeSignup();
    }

});