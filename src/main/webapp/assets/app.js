/**
 * SkillHub Training Academy — Client-side UI Enhancements
 * Lightweight vanilla JS for form validation, mobile nav, and UX improvements
 * No external dependencies, no build step required
 */

(function() {
  'use strict';

  // ============================================================
  // Utility Functions
  // ============================================================
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  const debounce = (fn, wait) => {
    let t;
    return (...args) => { clearTimeout(t); t = setTimeout(() => fn(...args), wait); };
  };

  // ============================================================
  // Mobile Navigation Toggle
  // ============================================================
  function initMobileNav() {
    const toggle = $('.nav-toggle');
    const nav = $('.nav');
    if (!toggle || !nav) return;

    toggle.addEventListener('click', () => {
      const isOpen = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', isOpen);
      toggle.setAttribute('aria-label', isOpen ? 'Close navigation menu' : 'Open navigation menu');
    });

    // Close on link click
    $$('.nav-link', nav).forEach(link => {
      link.addEventListener('click', () => {
        nav.classList.remove('open');
        toggle.setAttribute('aria-expanded', 'false');
      });
    });

    // Close on outside click
    document.addEventListener('click', (e) => {
      if (!toggle.contains(e.target) && !nav.contains(e.target)) {
        nav.classList.remove('open');
        toggle.setAttribute('aria-expanded', 'false');
      }
    });

    // Close on Escape
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && nav.classList.contains('open')) {
        nav.classList.remove('open');
        toggle.setAttribute('aria-expanded', 'false');
        toggle.focus();
      }
    });
  }

  // ============================================================
  // Form Validation Enhancement
  // ============================================================
  const validationMessages = {
    valueMissing: 'This field is required.',
    typeMismatch: {
      email: 'Please enter a valid email address.',
      url: 'Please enter a valid URL.',
    },
    tooShort: (el) => `Please enter at least ${el.minLength} characters.`,
    tooLong: (el) => `Please enter no more than ${el.maxLength} characters.`,
    patternMismatch: (el) => el.title || 'Please match the required format.',
    rangeUnderflow: (el) => `Value must be ${el.min} or greater.`,
    rangeOverflow: (el) => `Value must be ${el.max} or less.`,
    stepMismatch: 'Please enter a valid value.',
    badInput: 'Please enter a valid value.',
  };

  function getValidationMessage(el) {
    const validity = el.validity;
    if (validity.valid) return '';

    for (const key in validationMessages) {
      if (validity[key]) {
        const msg = validationMessages[key];
        return typeof msg === 'function' ? msg(el) : msg;
      }
    }
    return 'Invalid value.';
  }

  function showError(el, message) {
    clearError(el);
    el.setAttribute('aria-invalid', 'true');
    el.setAttribute('aria-describedby', `${el.id}-error`);

    const errorEl = document.createElement('div');
    errorEl.id = `${el.id}-error`;
    errorEl.className = 'form-error';
    errorEl.setAttribute('role', 'alert');
    errorEl.textContent = message;

    el.parentNode.appendChild(errorEl);
  }

  function clearError(el) {
    el.removeAttribute('aria-invalid');
    el.removeAttribute('aria-describedby');
    const existing = $('#' + el.id + '-error');
    if (existing) existing.remove();
  }

  function validateField(el) {
    if (!el.checkValidity()) {
      showError(el, getValidationMessage(el));
      return false;
    }
    clearError(el);
    return true;
  }

  function initFormValidation() {
    const forms = $$('form[data-validate]');
    if (!forms.length) return;

    forms.forEach(form => {
      // Validate on blur
      $$('input, select, textarea', form).forEach(el => {
        if (el.type === 'hidden' || el.type === 'submit' || el.type === 'button') return;

        el.addEventListener('blur', () => validateField(el), { passive: true });
        el.addEventListener('input', debounce(() => {
          if (el.getAttribute('aria-invalid') === 'true') validateField(el);
        }, 300), { passive: true });
      });

      // Validate on submit
      form.addEventListener('submit', (e) => {
        let isValid = true;
        $$('input, select, textarea', form).forEach(el => {
          if (el.type === 'hidden' || el.type === 'submit' || el.type === 'button') return;
          if (!validateField(el)) isValid = false;
        });

        // Check password confirmation
        const password = form.querySelector('input[name="password"]');
        const confirm = form.querySelector('input[name="confirm"]');
        if (password && confirm && password.value !== confirm.value) {
          showError(confirm, 'Passwords do not match.');
          isValid = false;
        }

        if (!isValid) {
          e.preventDefault();
          // Focus first invalid field
          const firstInvalid = form.querySelector('[aria-invalid="true"]');
          if (firstInvalid) firstInvalid.focus();
        }
      });
    });

    // Enable validation on all forms with required fields
    $$('form').forEach(form => {
      if ($$('input[required], select[required], textarea[required]', form).length) {
        form.setAttribute('data-validate', 'true');
      }
    });
  }

  // ============================================================
  // Password Strength Indicator
  // ============================================================
  function initPasswordStrength() {
    const passwordInputs = $$('input[type="password"][data-strength]');
    if (!passwordInputs.length) return;

    const strengthLabels = ['Very weak', 'Weak', 'Fair', 'Good', 'Strong'];
    const strengthColors = ['var(--color-error)', 'var(--color-error)', 'var(--color-warning)', 'var(--color-info)', 'var(--color-success)'];

    function calculateStrength(password) {
      let score = 0;
      if (password.length >= 8) score++;
      if (password.length >= 12) score++;
      if (/[a-z]/.test(password) && /[A-Z]/.test(password)) score++;
      if (/\d/.test(password)) score++;
      if (/[^a-zA-Z0-9]/.test(password)) score++;
      return Math.min(score, 4);
    }

    passwordInputs.forEach(input => {
      const meter = document.createElement('div');
      meter.className = 'password-strength';
      meter.style.cssText = 'height: 4px; border-radius: 2px; background: var(--border-light); margin-top: 6px; overflow: hidden;';
      meter.innerHTML = '<div style="width: 0%; height: 100%; border-radius: 2px; transition: width 0.3s, background-color 0.3s;"></div>';
      input.parentNode.insertBefore(meter, input.nextSibling);

      const bar = meter.querySelector('div');
      const label = document.createElement('span');
      label.className = 'form-hint';
      label.style.display = 'block';
      meter.parentNode.insertBefore(label, meter.nextSibling);

      input.addEventListener('input', () => {
        const strength = calculateStrength(input.value);
        const width = ((strength + 1) / 5) * 100;
        bar.style.width = `${width}%`;
        bar.style.backgroundColor = strengthColors[strength];
        label.textContent = input.value ? `Password strength: ${strengthLabels[strength]}` : '';
      });
    });
  }

  // ============================================================
  // Flash Message Auto-dismiss
  // ============================================================
  function initFlashMessages() {
    const alerts = $$('.alert:not(.alert-dismissible)');
    alerts.forEach(alert => {
      // Add dismiss button if not present
      if (!alert.querySelector('.alert-close')) {
        const closeBtn = document.createElement('button');
        closeBtn.type = 'button';
        closeBtn.className = 'alert-close';
        closeBtn.setAttribute('aria-label', 'Dismiss');
        closeBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>';
        closeBtn.addEventListener('click', () => {
          alert.style.animation = 'fadeIn 0.2s reverse forwards';
          setTimeout(() => alert.remove(), 200);
        });
        alert.classList.add('alert-dismissible');
        alert.appendChild(closeBtn);
      }
    });

    // Auto-dismiss after 5 seconds for success/info alerts
    $$('.alert-success, .alert-info').forEach(alert => {
      setTimeout(() => {
        if (alert.isConnected) {
          alert.style.animation = 'fadeIn 0.3s reverse forwards';
          setTimeout(() => alert.remove(), 300);
        }
      }, 5000);
    });
  }

  // ============================================================
  // Table Enhancements
  // ============================================================
  function initTables() {
    // Add responsive wrapper indicator
    $$('.table-wrapper').forEach(wrapper => {
      if (wrapper.scrollWidth > wrapper.clientWidth) {
        wrapper.setAttribute('data-scrollable', 'true');
      }
      wrapper.addEventListener('scroll', () => {
        wrapper.removeAttribute('data-scrollable');
      }, { once: true, passive: true });
    });

    // Add row hover highlight for keyboard navigation
    $$('.table tbody tr').forEach(row => {
      row.setAttribute('tabindex', '0');
      row.addEventListener('focus', () => row.classList.add('focused'), { passive: true });
      row.addEventListener('blur', () => row.classList.remove('focused'), { passive: true });
    });
  }

  // ============================================================
  // Tooltip for truncated text
  // ============================================================
  function initTooltips() {
    $$('[data-tooltip]').forEach(el => {
      el.addEventListener('mouseenter', () => {
        const tooltip = document.createElement('div');
        tooltip.className = 'tooltip';
        tooltip.textContent = el.dataset.tooltip;
        tooltip.style.cssText = `
          position: absolute; z-index: 1000; padding: 6px 10px;
          background: var(--gray-900); color: var(--gray-50);
          font-size: 12px; border-radius: 4px; white-space: nowrap;
          box-shadow: var(--shadow-lg); pointer-events: none;
        `;
        document.body.appendChild(tooltip);

        const rect = el.getBoundingClientRect();
        tooltip.style.left = `${rect.left + rect.width / 2 - tooltip.offsetWidth / 2}px`;
        tooltip.style.top = `${rect.top - tooltip.offsetHeight - 8}px`;

        el._tooltip = tooltip;
      }, { passive: true, once: true });

      el.addEventListener('mouseleave', () => {
        if (el._tooltip) {
          el._tooltip.remove();
          el._tooltip = null;
        }
      }, { passive: true });
    });
  }

  // ============================================================
  // Confirm Dangerous Actions
  // ============================================================
  function initConfirmActions() {
    $$('[data-confirm]').forEach(el => {
      el.addEventListener('click', (e) => {
        const message = el.dataset.confirm || 'Are you sure?';
        if (!confirm(message)) {
          e.preventDefault();
        }
      }, { passive: true });
    });
  }

  // ============================================================
  // Copy to Clipboard
  // ============================================================
  function initCopyButtons() {
    $$('[data-copy]').forEach(btn => {
      btn.addEventListener('click', async () => {
        const targetId = btn.dataset.copy;
        const target = document.getElementById(targetId);
        if (!target) return;

        const text = target.value || target.textContent;
        try {
          await navigator.clipboard.writeText(text);
          const original = btn.textContent;
          btn.textContent = 'Copied!';
          btn.classList.add('btn-success');
          setTimeout(() => {
            btn.textContent = original;
            btn.classList.remove('btn-success');
          }, 2000);
        } catch (err) {
          console.error('Copy failed:', err);
        }
      });
    });
  }

  // ============================================================
  // Smooth Scroll for Anchor Links
  // ============================================================
  function initSmoothScroll() {
    $$('a[href^="#"]').forEach(anchor => {
      anchor.addEventListener('click', (e) => {
        const targetId = anchor.getAttribute('href');
        if (targetId === '#') return;
        const target = document.querySelector(targetId);
        if (target) {
          e.preventDefault();
          target.scrollIntoView({ behavior: 'smooth', block: 'start' });
          target.focus({ preventScroll: true });
        }
      });
    });
  }

  // ============================================================
  // Initialize All
  // ============================================================
  function init() {
    // Wait for DOM ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', init);
      return;
    }

    initMobileNav();
    initFormValidation();
    initPasswordStrength();
    initFlashMessages();
    initTables();
    initTooltips();
    initConfirmActions();
    initCopyButtons();
    initSmoothScroll();

    // Add loaded class for CSS animations
    document.body.classList.add('js-loaded');

    // Dispatch custom event for other scripts
    document.dispatchEvent(new CustomEvent('skillhub:ready'));
  }

  init();

  // Expose public API
  window.SkillHub = {
    validateField,
    showError,
    clearError,
  };
})();