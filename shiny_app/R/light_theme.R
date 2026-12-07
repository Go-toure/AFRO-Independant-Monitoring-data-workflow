# ============================================================
# Light look (same family as the Administrative Data Operations Center and the LQAS app): white header with blue-underlined tabs, white
# bordered cards, light sidebar, KPI tiles with dark text. It only OVERRIDES R/constants_css_js.R; to go back to the dark look, delete the
# line `tags$style(HTML(LIGHT_CSS))` in app.R (or this file).
# ============================================================
LIGHT_CSS <- "
:root{--who:#009ADE;--ink:#1d2b36;--mut:#5f6f7c;--line:#dde5ea;--lbg:#f5f8fa;}
body{background:var(--lbg)!important;color:var(--ink)!important;}
.navbar{background:#fff!important;box-shadow:none!important;border-bottom:1px solid var(--line)!important;padding:8px 24px 0!important;}
.navbar-brand,.navbar-nav .nav-link{color:var(--mut)!important;font-weight:500!important;}
.navbar-nav .nav-link{border-radius:0!important;border-bottom:2px solid transparent!important;padding:10px 14px!important;margin:0 2px!important;}
.navbar-nav .nav-link:hover{color:var(--who)!important;background:transparent!important;}
.navbar-nav .nav-link.active{color:var(--who)!important;font-weight:600!important;background:transparent!important;border-bottom-color:var(--who)!important;}
.card{border:1px solid var(--line)!important;border-radius:10px!important;box-shadow:none!important;background:#fff!important;}
.card:hover{box-shadow:0 2px 10px rgba(16,24,40,.07)!important;}
.card-header{border-bottom:1px solid #eef2f5!important;}
.kpi{background:#fff!important;color:var(--ink)!important;border:1px solid var(--line)!important;border-radius:10px!important;box-shadow:none!important;padding:14px 16px!important;}
.kpi:hover{transform:none!important;box-shadow:0 2px 10px rgba(16,24,40,.07)!important;}
.kpi::before,.kpi::after{display:none!important;}
.kpi-icon{opacity:1!important;font-size:1.5rem!important;}
.kpi-label{color:var(--mut)!important;opacity:1!important;margin-top:8px!important;}
.kpi-val{color:var(--ink)!important;font-size:1.6rem!important;font-weight:700!important;}
.kpi-sub{color:var(--mut)!important;opacity:1!important;}
.kpi-blue{background:#fff!important;border-top:3px solid #009ADE!important;} .kpi-blue .kpi-icon{color:#009ADE!important;}
.kpi-teal{background:#fff!important;border-top:3px solid #00C9C8!important;} .kpi-teal .kpi-icon{color:#00908F!important;}
.kpi-green{background:#fff!important;border-top:3px solid #27AE60!important;} .kpi-green .kpi-icon{color:#27AE60!important;}
.kpi-orange{background:#fff!important;border-top:3px solid #E8730A!important;} .kpi-orange .kpi-icon{color:#E8730A!important;}
.kpi-purple{background:#fff!important;border-top:3px solid #8E44AD!important;} .kpi-purple .kpi-icon{color:#8E44AD!important;}
.kpi-red{background:#fff!important;border-top:3px solid #C0392B!important;} .kpi-red .kpi-icon{color:#C0392B!important;}
.bslib-sidebar-layout>.sidebar{background:#fff!important;border:1px solid var(--line)!important;box-shadow:none!important;}
.bslib-sidebar-layout>.sidebar label,.bslib-sidebar-layout>.sidebar .shiny-input-container>label,.bslib-sidebar-layout>.sidebar h6{color:var(--mut)!important;}
.bslib-sidebar-layout>.sidebar .form-select,.bslib-sidebar-layout>.sidebar .form-control{background:#fff!important;border:1px solid #cfd8de!important;color:var(--ink)!important;}
.bslib-sidebar-layout>.sidebar .form-select option{background:#fff;color:var(--ink);}
.bslib-sidebar-layout>.sidebar hr{border-color:var(--line)!important;}
.bslib-sidebar-layout>.collapse-toggle{background:#fff!important;border:1px solid var(--line)!important;color:var(--mut)!important;}
.sec-title{color:var(--ink)!important;}
.btn-primary{background:var(--who)!important;color:#fff!important;}
.form-control,.form-select,.selectize-input{background:#fff!important;}
table.dataTable thead th{color:var(--ink)!important;border-bottom:1px solid var(--line)!important;}

/* ---- Operations Center layout: header, boxed main tabs, sub-tabs, Home list, filters, tables, buttons ---- */
.container-fluid{max-width:1500px;margin:0 auto;padding:14px 20px 40px!important;}
.oc-head{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:12px;}
.oc-title{font-size:1.45rem;font-weight:700;color:var(--ink);line-height:1.2;}
.oc-sub{font-size:.8rem;color:var(--mut);}
.oc-right{display:flex;align-items:center;gap:8px;padding-top:4px;}
.oc-right .shiny-html-output{display:flex;align-items:center;gap:8px;}
.oc-user{font-size:.8rem;color:var(--mut);max-width:260px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
.topbtn{background:#fff!important;border:1px solid #1d2b36!important;color:#1d2b36!important;border-radius:4px!important;padding:3px 9px!important;font-size:.8rem!important;line-height:1.4!important;}
.topbtn:hover{background:#eef6fb!important;border-color:var(--who)!important;color:var(--who)!important;}
.maintabs>.nav-tabs{border-bottom:1px solid var(--line);margin-bottom:12px;}
.maintabs>.nav-tabs .nav-link{color:var(--who);border:1px solid transparent;border-radius:0;padding:8px 16px;font-weight:500;margin-bottom:-1px;background:transparent;}
.maintabs>.nav-tabs .nav-link:hover{color:#006fa0;background:transparent;}
.maintabs>.nav-tabs .nav-link.active{color:var(--ink);font-weight:600;background:var(--lbg);border:1px solid var(--line);border-top:2px solid var(--who);border-bottom-color:var(--lbg);}
.subtabs .nav-tabs{border-bottom:1px solid var(--line);margin:4px 0 12px;}
.subtabs .nav-tabs .nav-link{color:var(--mut);border:0;border-bottom:2px solid transparent;border-radius:0;padding:6px 14px;font-weight:500;margin-bottom:-1px;background:transparent;}
.subtabs .nav-tabs .nav-link:hover{color:var(--who);}
.subtabs .nav-tabs .nav-link.active{color:var(--who);font-weight:600;background:transparent;border-bottom-color:var(--who);}
h3.sec{font-size:1.15rem;font-weight:600;margin:22px 0 10px;color:var(--ink);}
.todo-h{font-size:1rem;font-weight:600;margin-bottom:2px;}
.todo-s{font-size:.78rem;color:var(--mut);margin-bottom:8px;}
.todo-i{display:flex;gap:12px;align-items:baseline;padding:3px 0;line-height:1.35;}
.todo-i>span{margin:0;}
.todo-k{font-weight:700;min-width:42px;font-size:.85rem;}
.todo-k.DO{color:#1E8449;} .todo-k.LOOK{color:#1a73a7;} .todo-k.OK{color:#1E8449;}
.todo-w{font-size:.78rem;color:var(--mut);}
.filters label.control-label,.filters .control-label{font-size:.68rem;letter-spacing:.06em;text-transform:uppercase;color:var(--mut);font-weight:600;margin-bottom:3px;}
.filters .card-body{padding:12px 16px;} .filters .form-group,.filters .shiny-input-container{margin-bottom:6px;}
.selectize-input,.form-select,.form-control{min-height:34px;border:1px solid #d5dee4!important;border-radius:6px!important;box-shadow:none!important;background:#fff!important;color:var(--ink)!important;}
.selectize-input.focus{border-color:var(--who)!important;box-shadow:0 0 0 3px rgba(0,154,222,.12)!important;}
.selectize-control.multi .selectize-input>div{background:#e6f3fb;color:#0b5f8a;border:1px solid #cfe6f3;border-radius:4px;padding:1px 6px;font-size:.82rem;}
.selectize-dropdown{border:1px solid #d5dee4;border-radius:6px;box-shadow:0 6px 18px rgba(29,43,54,.08);}
.selectize-dropdown .active{background:#eaf5fc;color:var(--ink);}
table.dataTable thead th,table.dataTable thead td{font-weight:600!important;color:var(--ink)!important;background:#fff!important;border-bottom:1px solid var(--line)!important;padding:8px 10px;}
table.dataTable>tbody>tr>*,table.dataTable.stripe>tbody>tr.odd>*,table.dataTable.table-striped>tbody>tr:nth-of-type(odd)>*{background:#fff!important;box-shadow:none!important;--bs-table-bg-type:#fff;--bs-table-accent-bg:transparent;color:var(--ink)!important;}
table.dataTable>tbody>tr>td{border-top:0;border-bottom:1px solid #eef2f5;padding:7px 10px;}
table.dataTable>tbody>tr:hover>*{background:#f3f9fd!important;}
table.dataTable.no-footer{border-bottom:1px solid var(--line);}
div.dataTables_scrollHead,div.dataTables_scrollBody,.dataTables_wrapper{background:#fff;}
div.dataTables_scrollBody{border-bottom:0!important;}
.dataTables_wrapper .dataTables_scrollBody::-webkit-scrollbar{width:8px;height:8px;} .dataTables_wrapper .dataTables_scrollBody::-webkit-scrollbar-thumb{background:#d5dee4;border-radius:4px;}
.dataTables_info,.dataTables_wrapper .dataTables_filter label{color:var(--mut)!important;font-size:.8rem;}
.step-btn{background:#fff!important;border:1px solid var(--line)!important;color:var(--ink)!important;text-align:left;font-size:.84rem;padding:6px 10px;border-radius:6px!important;font-weight:500;}
.step-btn:hover,.step-btn:focus{border-color:var(--who)!important;color:var(--who)!important;background:#f3f9fd!important;}
.step-btn.small-btn{font-size:.78rem;color:var(--mut)!important;padding:4px 10px;}
.stop-btn{background:#fff!important;border:1px solid #e3b4ae!important;color:#C0392B!important;border-radius:6px!important;font-size:.84rem;padding:6px 10px;}
.stop-btn:hover:not(:disabled){background:#fdf1ef!important;border-color:#C0392B!important;}
.stop-btn:disabled{opacity:.5;}
#cr_run.run-btn,.run-btn{background:#e9eef2!important;border:1px solid #d3dce3!important;color:var(--ink)!important;border-radius:6px!important;font-weight:600;padding:8px 10px;}
.run-btn:hover,.run-btn:focus{background:#dde5ea!important;border-color:#c4cfd8!important;}
.dl-btn{background:#dcedf8!important;border:1px solid #bddbee!important;color:var(--ink)!important;border-radius:6px!important;font-weight:600;padding:6px 14px;}
.dl-btn:hover,.dl-btn:focus{background:#cde5f4!important;border-color:#a9d0e7!important;}
#log_pre,#dl_raw_log_pre,#cr_log_pre,#rpt_console{background:#fafcfd!important;color:#2b3a45!important;border:1px solid var(--line)!important;font-family:'JetBrains Mono',Consolas,monospace;font-size:.76rem;border-radius:8px;padding:12px;}
.pl-scroll{overflow:visible;}
.im-light-tbl div.dataTables_scrollBody table.dataTable thead tr th,.im-light-tbl div.dataTables_scrollBody table.dataTable thead tr td{padding-top:0!important;padding-bottom:0!important;border:0!important;line-height:0!important;height:0!important;font-size:0!important;background:transparent!important;}
.im-light-tbl div.dataTables_scrollBody table.dataTable thead tr th *,.im-light-tbl div.dataTables_scrollBody table.dataTable thead tr td *{display:none!important;}
.im-light-tbl div.dataTables_scrollBody table.dataTable{border-top:0!important;}
.im-light-tbl div.dataTables_scrollBody table.dataTable>tbody>tr:first-child>td{border-top:0!important;}
.im-light-tbl div.dataTables_scrollHead{border-bottom:0!important;}
.im-light-tbl table.table>:not(:first-child){border-top:0!important;}
.im-light-tbl table.table>thead{border-bottom-color:transparent!important;}
/* ---- match the LQAS app: flat cards and tiles, no accent bars, no lift on hover ---- */
.kpi2{min-height:0!important;border-radius:10px!important;padding:12px 16px!important;border:1px solid var(--line)!important;border-top:1px solid var(--line)!important;box-shadow:none!important;background:#fff!important;display:block!important;}
.kpi2:hover{transform:none!important;box-shadow:none!important;}
.kpi2-label{font-size:.68rem!important;letter-spacing:.06em!important;font-weight:600!important;color:var(--mut)!important;}
.kpi2-body{margin-top:4px!important;}
.kpi2-val{font-size:1.2rem!important;font-weight:700!important;line-height:1.15!important;letter-spacing:0!important;color:var(--ink)!important;}
.kpi2-sub,.kpi2-body>div:not(.kpi2-val){font-size:.8rem;color:var(--mut)!important;}
.card>.card-header{border-top:0!important;background:#fff!important;font-weight:600;color:var(--ink);}
.card:hover{box-shadow:none!important;}
.card{animation:none!important;}
.kpi2-val.kpi2-long{font-size:.95rem!important;}
"
