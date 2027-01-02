
/* =========================================
   QUAVEMUSIC — JAVASCRIPT
   Version: 1.0
   ========================================= */

document.addEventListener("DOMContentLoaded", function () {

  // MOBILE NAVIGATION
  const menuToggle = document.getElementById("menuToggle");
  const navLinks = document.getElementById("navLinks");

  if (menuToggle && navLinks) {

    menuToggle.addEventListener("click", function () {

      const isOpen = navLinks.classList.toggle("active");

      menuToggle.setAttribute("aria-expanded", String(isOpen));

      menuToggle.textContent = isOpen ? "✕" : "☰";

    });

    // Close menu when a navigation link is clicked
    navLinks.querySelectorAll("a").forEach(function (link) {

      link.addEventListener("click", function () {

        navLinks.classList.remove("active");

        menuToggle.setAttribute("aria-expanded", "false");

        menuToggle.textContent = "☰";

      });

    });

    // Close menu when clicking outside
    document.addEventListener("click", function (event) {

      const clickedInsideMenu = navLinks.contains(event.target);

      const clickedToggle = menuToggle.contains(event.target);

      if (!clickedInsideMenu && !clickedToggle) {

        navLinks.classList.remove("active");

        menuToggle.setAttribute("aria-expanded", "false");

        menuToggle.textContent = "☰";

      }

    });

  }

  // DYNAMIC COPYRIGHT YEAR
  const copyrightText = document.querySelector(".footer-bottom p");

  if (copyrightText) {

    copyrightText.textContent =
      "© " + new Date().getFullYear() +
      " QuaveMusic. All rights reserved.";

  }

  // SMOOTH SCROLL FOR INTERNAL LINKS
  document.querySelectorAll('a[href^="#"]').forEach(function (link) {

    link.addEventListener("click", function (event) {

      const targetId = link.getAttribute("href");

      if (targetId === "#") return;

      const target = document.querySelector(targetId);

      if (target) {

        event.preventDefault();

        target.scrollIntoView({
          behavior: "smooth",
          block: "start"
        });

      }

    });

  });

  // INITIALIZE HOMEPAGE
  console.log("QuaveMusic homepage initialized successfully.");

});
