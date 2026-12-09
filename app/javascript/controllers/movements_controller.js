import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="movements"
export default class extends Controller {
  connect() {
    if (DataTable.isDataTable('#movements_table')) {
      return;
    }

    this.table = new DataTable(this.element, {
      processing: true,
      serverSide: true,
      pageLength: 25,
      columnControl: [
        {
          target: 0,
          content: ['orderStatus']
        },
        {
          target: 1,
          content: ['searchText']
        }
      ],
      columnDefs: [
        {
          targets: [3],
          columnControl: {
            target: 1,
            content: ['searchDateTime']
          }
        },
        {
          targets: [2],
          columnControl: {
            target: 1,
            content: ['searchDateTime']
          }
        }
      ],
      ordering: {
        indicators: false
      },
      layout: {
        topStart: {
          buttons: ['copy', 'csv', 'excel', 'pdf', 'print']
        },
        topEnd: null,
      },
      ajax: {
        url: "/movements/data",
        type: "GET",
        error: (xhr, error, thrown) => {
          console.error("Error AJAX:", xhr.status, error, thrown)
          console.error(xhr.responseText)
        }
      },
      columnDefs: [
        {
          targets: [3],
          columnControl: {
            target: 1,
            content: ['searchDateTime'] 
          }
        }
      ],
      columns: [
        { data: "rfc" },
        { data: "nombre" },
        { 
          data: "tipo_mov",
          render: function (data, type, row) {
            if (type !== "display") return data;

            return `<a href="/movements/${row.id}"
                      class="hover:underline cursor-pointer">
                      ${data}
                    </a>`;
          }
        },
        { data: "fecha_inicio" },
        { data: "tipo_empleado" },
        { data: "desc_puesto" },
        { data: "clave_presupuestal" },
        { data: "adscripcion" }
      ],
      order: []
    })
  }
}
