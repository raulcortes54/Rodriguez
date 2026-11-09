/* =========================================================
   PEPITO'S STORE — SCRIPT.JS
   Igual que en ShadowNox, el JavaScript solo anima y controla
   la interfaz; el registro y el login los hace Python (Flask).

   1. Menú móvil (hamburguesa)
   2. Buscador móvil
   3. Ventanas modales (iniciar sesión / registro)
   4. Menú desplegable (dropdown del administrador)
   5. Ver / ocultar contraseña
   6. Animaciones de scroll (IntersectionObserver)
   7. Hero: parallax ligero
   8. Scroll suave para anclas
   ========================================================= */

(function () {
    'use strict';

    /* ============ 1. MENÚ MÓVIL (HAMBURGUESA) ============ */
    const hamburger = document.getElementById('hamburger');
    const navMenu = document.getElementById('nav-menu');
    const navClose = document.getElementById('nav-close');
    const navOverlay = document.getElementById('nav-overlay');

    function openMenu() {
        navMenu.classList.add('is-open');
        navOverlay.classList.add('is-visible');
        hamburger.setAttribute('aria-expanded', 'true');
        document.body.style.overflow = 'hidden';
    }

    function closeMenu() {
        navMenu.classList.remove('is-open');
        navOverlay.classList.remove('is-visible');
        hamburger.setAttribute('aria-expanded', 'false');
        document.body.style.overflow = '';
    }

    if (hamburger) {
        hamburger.addEventListener('click', () => {
            const isOpen = navMenu.classList.contains('is-open');
            isOpen ? closeMenu() : openMenu();
        });
    }
    if (navClose) navClose.addEventListener('click', closeMenu);
    if (navOverlay) navOverlay.addEventListener('click', closeMenu);

    document.querySelectorAll('.nav-link').forEach((link) => {
        link.addEventListener('click', () => {
            if (window.innerWidth <= 760) closeMenu();
        });
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') closeMenu();
    });

    /* ============ 2. BUSCADOR MÓVIL ============ */
    const searchToggle = document.getElementById('search-toggle');
    const searchForm = document.querySelector('.search-form');
    if (searchToggle && searchForm) {
        searchToggle.addEventListener('click', () => {
            searchForm.style.display = searchForm.style.display === 'flex' ? 'none' : 'flex';
            if (searchForm.style.display === 'flex') {
                searchForm.style.position = 'absolute';
                searchForm.style.top = 'calc(100% + 6px)';
                searchForm.style.right = '20px';
                searchForm.style.zIndex = '50';
                searchForm.querySelector('input').focus();
            }
        });
    }

    /* ============ 3. VENTANAS MODALES ============ */
    function openModal(id) {
        const modal = document.getElementById(id);
        if (!modal) return;
        document.querySelectorAll('.modal.is-open').forEach(closeModal);
        closeMenu();
        modal.classList.add('is-open');
        modal.setAttribute('aria-hidden', 'false');
        document.body.classList.add('modal-abierto');
    }

    function closeModal(modal) {
        modal.classList.remove('is-open');
        modal.setAttribute('aria-hidden', 'true');
        document.body.classList.remove('modal-abierto');
    }

    document.querySelectorAll('[data-modal-open]').forEach((el) => {
        el.addEventListener('click', (e) => {
            e.preventDefault();
            openModal(el.dataset.modalOpen);
        });
    });

    document.querySelectorAll('[data-modal-close]').forEach((el) => {
        el.addEventListener('click', () => closeModal(el.closest('.modal')));
    });

    // Si Flask mandó un mensaje (contraseña incorrecta / usuario inexistente), abrir el modal de login
    document.querySelectorAll('.modal').forEach((modal) => {
        if (modal.querySelector('.alert')) openModal(modal.id);
    });

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') document.querySelectorAll('.modal.is-open').forEach(closeModal);
    });

    /* ============ 4. MENÚ DESPLEGABLE ============ */
    document.querySelectorAll('.dropdown-toggle').forEach((btn) => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const isOpen = btn.closest('.dropdown').classList.toggle('is-open');
            btn.setAttribute('aria-expanded', String(isOpen));
        });
    });

    document.addEventListener('click', (e) => {
        if (!e.target.closest('.dropdown')) {
            document.querySelectorAll('.dropdown.is-open').forEach((d) => d.classList.remove('is-open'));
        }
    });

    /* ============ 5. VER / OCULTAR CONTRASEÑA ============ */
    document.querySelectorAll('.js-toggle-pwd').forEach((btn) => {
        btn.addEventListener('click', () => {
            const input = btn.parentElement.querySelector('input');
            const visible = input.type === 'text';
            input.type = visible ? 'password' : 'text';
            btn.textContent = visible ? 'Ver' : 'Ocultar';
        });
    });

    /* ============ 6. ANIMACIONES DE SCROLL ============ */
    const revealEls = document.querySelectorAll('.reveal');

    if ('IntersectionObserver' in window) {
        const observer = new IntersectionObserver(
            (entries) => {
                entries.forEach((entry) => {
                    if (entry.isIntersecting) {
                        // Pequeño retraso escalonado para elementos dentro de una misma grilla
                        const delay = entry.target.dataset.revealDelay || 0;
                        setTimeout(() => entry.target.classList.add('active'), delay);
                        observer.unobserve(entry.target);
                    }
                });
            },
            { threshold: 0.15, rootMargin: '0px 0px -40px 0px' }
        );

        revealEls.forEach((el, i) => {
            // Escalonar ligeramente tarjetas dentro del mismo grid
            if (el.closest('.cat-grid, .prod-grid, .col-grid, .ben-grid')) {
                el.dataset.revealDelay = (i % 6) * 70;
            }
            observer.observe(el);
        });
    } else {
        // Fallback: mostrar todo si el navegador no soporta IntersectionObserver
        revealEls.forEach((el) => el.classList.add('active'));
    }

    /* ============ 7. HERO: PARALLAX LIGERO ============ */
    const heroFigure = document.getElementById('hero-figure');
    const hero = document.getElementById('hero');

    if (heroFigure && hero && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
        window.addEventListener('scroll', () => {
            const scrollY = window.scrollY;
            const heroHeight = hero.offsetHeight;
            if (scrollY < heroHeight) {
                const offset = scrollY * 0.12;
                heroFigure.style.transform = `translateY(${offset}px)`;
            }
        }, { passive: true });
    }

    /* ============ 8. SCROLL SUAVE PARA ANCLAS ============ */
    document.querySelectorAll('a[href^="#"]').forEach((anchor) => {
        anchor.addEventListener('click', (e) => {
            const targetId = anchor.getAttribute('href');
            if (targetId.length > 1) {
                const targetEl = document.querySelector(targetId);
                if (targetEl) {
                    e.preventDefault();
                    const headerOffset = document.getElementById('site-header').offsetHeight;
                    const targetPosition = targetEl.getBoundingClientRect().top + window.scrollY - headerOffset - 10;
                    window.scrollTo({ top: targetPosition, behavior: 'smooth' });
                }
            }
        });
    });
})();
