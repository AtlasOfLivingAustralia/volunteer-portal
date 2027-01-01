(function () {
    const nav = document.getElementById('adminSidebarNav');
    const sidebar = document.getElementById('adminSidebar');

    // Highlight the sidebar item named by <meta name="admin-nav">
    const meta = document.querySelector('meta[name="admin-nav"]');
    const current = meta && nav.querySelector('[data-nav="' + meta.content + '"]');
    if (current) {
        current.classList.remove('text-danger');
        current.classList.add('active');
        current.setAttribute('aria-current', 'page');
    }

    // Sub menus, check the value of meta name admin-nav
    if (meta && meta.content) {
        if (meta.content === 'tutorials') {
            const tutorialsMenu = document.getElementById('tutorialsMenu');
            if (tutorialsMenu) {
                tutorialsMenu.classList.toggle('d-none', false);
            }
        } else if (meta.content === 'institutions') {
            const institutionsMenu = document.getElementById('institutionsMenu');
            if (institutionsMenu) {
                institutionsMenu.classList.toggle('d-none', false);
            }
        } else if (meta.content === 'messages') {
            const messagesMenu = document.getElementById('messagesMenu');
            if (messagesMenu) {
                messagesMenu.classList.toggle('d-none', false);
            }
        }
    }

    // "Jump to tool" filter
    document.getElementById('sidebarToolFilter').addEventListener('input', function (e) {
        const q = e.target.value.toLowerCase().trim();
        let total = 0;
        nav.querySelectorAll('.sidebar-group').forEach(function (group) {
            let visible = 0;
            group.querySelectorAll('.nav-item').forEach(function (item) {
                const match = item.textContent.toLowerCase().indexOf(q) !== -1;
                item.classList.toggle('d-none', !match);
                if (match) { visible++; }
            });
            group.classList.toggle('d-none', visible === 0);
            total += visible;
        });
        document.getElementById('sidebarNoMatch').classList.toggle('d-none', total > 0);
    });

    // Reset the off-canvas state when the window widens to the fixed sidebar
    const desktop = window.matchMedia('(min-width: 992px)');
    function showFixedSidebar() {
        if (!desktop.matches) { return; }
        const open = bootstrap.Offcanvas.getInstance(sidebar);
        if (open) { open.hide(); }
        sidebar.removeAttribute('aria-hidden');
    }
    desktop.addEventListener('change', showFixedSidebar);
    sidebar.addEventListener('hidden.bs.offcanvas', showFixedSidebar);
})();