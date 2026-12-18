(function () {
    var nav = document.getElementById('adminSidebarNav');
    var sidebar = document.getElementById('adminSidebar');

    // Highlight the sidebar item named by <meta name="admin-nav">
    var meta = document.querySelector('meta[name="admin-nav"]');
    var current = meta && nav.querySelector('[data-nav="' + meta.content + '"]');
    if (current) {
        current.classList.remove('text-danger');
        current.classList.add('active');
        current.setAttribute('aria-current', 'page');
    }

    // "Jump to tool" filter
    document.getElementById('sidebarToolFilter').addEventListener('input', function (e) {
        var q = e.target.value.toLowerCase().trim();
        var total = 0;
        nav.querySelectorAll('.sidebar-group').forEach(function (group) {
            var visible = 0;
            group.querySelectorAll('.nav-item').forEach(function (item) {
                var match = item.textContent.toLowerCase().indexOf(q) !== -1;
                item.classList.toggle('d-none', !match);
                if (match) { visible++; }
            });
            group.classList.toggle('d-none', visible === 0);
            total += visible;
        });
        document.getElementById('sidebarNoMatch').classList.toggle('d-none', total > 0);
    });

    // Reset the off-canvas state when the window widens to the fixed sidebar
    var desktop = window.matchMedia('(min-width: 992px)');
    function showFixedSidebar() {
        if (!desktop.matches) { return; }
        var open = bootstrap.Offcanvas.getInstance(sidebar);
        if (open) { open.hide(); }
        sidebar.removeAttribute('aria-hidden');
    }
    desktop.addEventListener('change', showFixedSidebar);
    sidebar.addEventListener('hidden.bs.offcanvas', showFixedSidebar);
})();