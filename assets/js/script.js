// Email links: the address is never written in the HTML source. Each
// .js-email link carries the address reversed in two parts, and the
// mailto: href is assembled here at runtime.
document.querySelectorAll('a.js-email').forEach((link) => {
    const reverse = (s) => s.split('').reverse().join('');
    const address = reverse(link.dataset.u || '') + '@' + reverse(link.dataset.d || '');
    link.href = 'mailto:' + address;
});

// Theme toggle. The saved theme is applied before first paint by the
// inline script in _includes/head.html; this only handles the button.
document.addEventListener('DOMContentLoaded', () => {
    const themeToggle = document.getElementById('theme-toggle');
    if (themeToggle) {
        themeToggle.addEventListener('click', () => {
            const root = document.documentElement;
            const theme = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-theme', theme);
            try { localStorage.setItem('theme', theme); } catch (e) {}
        });
    }

    // Custom cursor effect
    const cursor = document.querySelector('.cursor-dot');
    
    // Only enable custom cursor on non-touch devices
    if (cursor && !('ontouchstart' in window)) {
        cursor.style.display = 'block';
        
        document.addEventListener('mousemove', (e) => {
            cursor.style.left = e.clientX + 'px';
            cursor.style.top = e.clientY + 'px';
        });
        
        // Add pulse effect when clicking
        document.addEventListener('mousedown', () => {
            cursor.style.transform = 'translate(-50%, -50%) scale(0.7)';
        });
        
        document.addEventListener('mouseup', () => {
            cursor.style.transform = 'translate(-50%, -50%) scale(1)';
        });
    }
}); 