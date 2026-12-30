function countOptions(tableId, index) {
    const counts = new Map();

    document.querySelectorAll(`#${tableId} tbody tr td:nth-child(${index + 1})`).forEach((td) => {
        const value = td.textContent.trim();

        if (value) {
            counts.set(value, (counts.get(value) || 0) + 1);
        }
    });

    return [...counts]
        .sort(([a, countA], [b, countB]) => countB - countA || a.localeCompare(b, 'de'))
        .map(([value, count]) => ({
            label: `${value} (${count})`,
            value: DataTable.util.diacritics(value, false)
        }));
}

function updateInfo(table) {
    const info = table.page.info();

    document.querySelector('#custom-info-box').textContent =
        `${info.recordsDisplay} von ${info.recordsTotal} Einträgen`;
}

// ColumnControl has no tooltip option for buttons
function addSearchListTooltips(table) {
    table.columns().every(function () {
        const button = this.header(0).querySelector('.dtcc-button_searchlist');
        if (button) {
            button.title = 'Liste aller Werte öffnen und nach Werten filtern';
        }
    });
}

// ColumnControl renders the search-logic <select> without an accessible name
function labelSearchLogicSelects(table) {
    if (table.table().header().rows.length < 2) {
        return;
    }
    table.columns().every(function () {
        const label = this.header(0).querySelector('.dt-column-title').textContent.trim();
        const searchCell = this.header(1);
        const select = searchCell && searchCell.querySelector('span.dtcc select.form-select');
        if (select) {
            select.setAttribute('aria-label', `Suchmodus für ${label}`);
        }
    });
}

function labelSearchTextInputs(table) {
    table.columns().every(function () {
        const label = this.header(0)
            .querySelector('.dt-column-title')
            .textContent.trim();

        const searchCell = this.header(1);
        const input = searchCell?.querySelector('input.form-control');

        if (input) {
            input.setAttribute('aria-label', label);
        }
    });
}

// Builds a DataTable out of a plain HTML table whose <th> elements carry
// data-dt-* hints: data-dt-searchlist="true" adds a value-picker dropdown,
// data-dt-visible="false" hides a column by default; data-dt-colvis="true"
// makes a hidden column available in the column picker. A column's
// data-dt-column-search overrides the table-wide search input setting.
//
// opts.onInit(api) / opts.onDraw(api) / opts.onRowClick(event, tr, api) let
// callers (e.g. make_map_and_table.js) hook extra behaviour onto the table
// without duplicating the setup below.
function initDataTable(tableId, opts = {}) {
    // Unique cell values of a column with their row counts, as searchList options
    const orderColumn = document.querySelector(`#${tableId}`) .dataset.dtOrderColumn;
    const orderDir = document.querySelector(`#${tableId}`) .dataset.dtOrderDir || 'asc';
    const orderIndex = orderColumn ? [...document.querySelectorAll(`#${tableId} thead th`)] .findIndex(th => th.textContent.trim() === orderColumn) : -1;
    const columnSearch = document.querySelector(`#${tableId}`).dataset.dtColumnSearch === 'true';
    const columns = [];
    const noVisTargets = [0];

    document.querySelectorAll(`#${tableId} thead th`).forEach((th, index) => {
        const label = th.textContent.trim();
        const isVisible = th.dataset.dtVisible !== 'false';
        const searchColumn = th.dataset.dtColumnSearch === undefined
            ? columnSearch
            : th.dataset.dtColumnSearch === 'true';

        // columns hidden by default carry no end-user meaning on their own
        // (e.g. raw coordinates), so keep them out of the "Spalten" toggle too
        if (!isVisible && index !== 0 && th.dataset.dtColvis !== 'true') {
            noVisTargets.push(index);
        }

        const sortContent = [];

        if (th.dataset.dtOrderStatus !== 'false') {
            sortContent.push('orderStatus');
        }
        if (th.dataset.dtSearchlist === 'true') {
            sortContent.push({
                extend: 'dropdown',
                icon: 'search',
                iconActive: 'searchActive',
                className: 'searchlist',
                text: `Werte auswählen: ${label}`,
                content: [{ extend: 'searchList', options: countOptions(tableId, index) }]
            });
        }

        columns.push({
            data: label.toLowerCase(),
            visible: isVisible,
            columnControl: [
                {
                    target: 0,
                    content: sortContent
                },
                ...(searchColumn && (isVisible || th.dataset.dtColvis === 'true') ? [{
                    target: 1,
                    content: [
                        {
                            extend: 'searchText',
                            placeholder: label
                        }
                    ]
                }] : [])
            ]
        });
    });

    const table = new DataTable(`#${tableId}`, {
        columnDefs: [
            {
                targets: noVisTargets,
                className: 'noVis'
            }
        ],
        layout: {
            topStart: {
                buttons: [{
                        extend: 'colvis',
                        columns: ':not(.noVis)',
                    }]
            },
            topEnd: {
                buttons: [
                    {
                        extend: 'collection',
                        text: 'Export',
                        buttons: ['copy', 'csv', 'print']
                    }
                ]
            },
            bottomStart: 'pageLength',
            bottomEnd: 'paging'
        },
        language: {
            url: 'js/datatables_custom/de-DE.json',
        },
        order: orderIndex >= 0 ? [[orderIndex, orderDir]] : [],
            ordering: {
            indicators: false
        },
        initComplete: function () {
            const api = this.api();
            updateInfo(api);

            if (typeof opts.onInit === 'function') {
                opts.onInit(api);
            }
            // ColumnControl builds its search-row DOM asynchronously after initComplete fires
            setTimeout(() => {
                labelSearchLogicSelects(api);
		 labelSearchTextInputs(api);
                addSearchListTooltips(api);
            }, 0);
        },

        columns: columns,

        ordering: {
            indicators: false
        }
    });

    table.on('draw', function () {
        updateInfo(table);

        if (typeof opts.onDraw === 'function') {
            opts.onDraw(table);
        }
    });

    table.on('click', 'tbody tr', function (event) {
        if (typeof opts.onRowClick === 'function') {
            opts.onRowClick(event, this, table);
            return;
        }

        if (event.target.closest('a')) {
            return;
        }

        const link = this.querySelector('a');

        if (link) {
            link.click();
        }
    });

    return table;
}

// Auto-initialise the citation/work-list table used e.g. on listbibl.html.
// Pages with other tables (e.g. listplace.html) call initDataTable() themselves.
if (document.getElementById('myTable')) {
    initDataTable('myTable');
}
