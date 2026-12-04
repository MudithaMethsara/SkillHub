/**
 * SkillHub Training Academy - Minimal JavaScript
 * Handles: mobile menu, alert dismissal, CSRF token auto-append (if needed), confirmation dialogs
 * No heavy frameworks - vanilla ES6+
 */

(function() {
  'use strict';

  // --- Mobile Menu Toggle ---
  const menuToggle = document.querySelector('.mobile-menu-toggle');
  const mainNav = document.querySelector('.main-nav');

  if (menuToggle && mainNav) {
    menuToggle.addEventListener('click', function() {
      const isOpen = mainNav.classList.toggle('open');
      menuToggle.setAttribute('aria-expanded', isOpen);
    });

    // Close menu when clicking a link (mobile)
    mainNav.querySelectorAll('a').forEach(link => {
      link.addEventListener('click', () => {
        mainNav.classList.remove('open');
        menuToggle.setAttribute('aria-expanded', 'false');
      });
    });

    // Close menu on outside click
    document.addEventListener('click', function(e) {
      if (!mainNav.contains(e.target) && !menuToggle.contains(e.target)) {
        mainNav.classList.remove('open');
        menuToggle.setAttribute('aria-expanded', 'false');
      }
    });
  }

  // --- Alert Dismissal ---
  document.addEventListener('click', function(e) {
    const closeBtn = e.target.closest('.alert-close');
    if (closeBtn) {
      const alert = closeBtn.closest('.alert');
      if (alert) {
        alert.style.animation = 'fadeOut 0.2s ease forwards';
        setTimeout(() => alert.remove(), 200);
      }
    }
  });

  // Auto-dismiss alerts after 5 seconds (optional)
  document.querySelectorAll('.alert:not(.alert-error)').forEach(alert => {
    setTimeout(() => {
      if (alert.parentNode) {
        alert.style.animation = 'fadeOut 0.2s ease forwards';
        setTimeout(() => alert.remove(), 200);
      }
    }, 5000);
  });

  // --- Password Confirmation Validation ---
  document.querySelectorAll('form').forEach(form => {
    const newPwd = form.querySelector('#newPassword, #password');
    const confirmPwd = form.querySelector('#confirmPassword');

    if (newPwd && confirmPwd) {
      function validate() {
        if (newPwd.value && confirmPwd.value && newPwd.value !== confirmPwd.value) {
          confirmPwd.setCustomValidity('Passwords do not match');
        } else {
          confirmPwd.setCustomValidity('');
        }
      }
      newPwd.addEventListener('input', validate);
      confirmPwd.addEventListener('input', validate);
    }
  });

  // --- CSRF Token Auto-Append for AJAX (if used) ---
  // Not needed for standard form submissions (token in hidden input)
  // But available for future AJAX calls
  window.getCsrfToken = function() {
    const meta = document.querySelector('meta[name="_csrf"]');
    const input = document.querySelector('input[name="_csrf"]');
    return (meta && meta.content) || (input && input.value) || '';
  };

  // --- Reset Password Modal (Admin User List) ---
  window.resetPassword = function(userId, username) {
    const modal = document.getElementById('resetPwdModal');
    const userIdInput = document.getElementById('resetUserId');
    const usernameEl = document.getElementById('resetUsername');
    const passwordInput = document.getElementById('newPassword');

    if (modal && userIdInput && usernameEl) {
      userIdInput.value = userId;
      usernameEl.textContent = username;
      modal.hidden = false;
      modal.setAttribute('aria-modal', 'true');
      document.body.style.overflow = 'hidden';

      // Focus password field after animation
      setTimeout(() => passwordInput?.focus(), 100);
    }
  };

  // Modal close handlers
  document.addEventListener('click', function(e) {
    const modal = document.getElementById('resetPwdModal');
    if (!modal || modal.hidden) return;

    const closeBtn = e.target.closest('.modal-close, .modal-overlay');
    if (closeBtn) {
      modal.hidden = true;
      modal.removeAttribute('aria-modal');
      document.body.style.overflow = '';
      document.getElementById('resetPwdForm')?.reset();
    }
  });

  // Close modal on Escape key
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
      const modal = document.getElementById('resetPwdModal');
      if (modal && !modal.hidden) {
        modal.hidden = true;
        modal.removeAttribute('aria-modal');
        document.body.style.overflow = '';
        document.getElementById('resetPwdForm')?.reset();
      }
    }
  });

  // --- Form Validation Enhancement ---
  // Add native validation styling
  document.addEventListener('invalid', function(e) {
    const field = e.target;
    field.classList.add('invalid');
    field.setAttribute('aria-invalid', 'true');
  }, true);

  document.addEventListener('input', function(e) {
    const field = e.target;
    if (field.classList.contains('invalid') && field.checkValidity()) {
      field.classList.remove('invalid');
      field.removeAttribute('aria-invalid');
    }
  });

  // --- Smooth Scroll for Anchor Links ---
  document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function(e) {
      const targetId = this.getAttribute('href').slice(1);
      const target = document.getElementById(targetId);
      if (target) {
        e.preventDefault();
        target.scrollIntoView({ behavior: 'smooth', block: 'start' });
        target.focus({ preventScroll: true });
      }
    });
  });

  // --- Print Button (if any) ---
  document.querySelectorAll('[data-print]').forEach(btn => {
    btn.addEventListener('click', () => window.print());
  });

  console.log('SkillHub app.js loaded');
})();