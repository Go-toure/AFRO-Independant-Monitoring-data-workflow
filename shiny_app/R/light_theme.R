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
"
