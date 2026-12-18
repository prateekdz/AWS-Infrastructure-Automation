#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y nginx

systemctl enable nginx

mkdir -p /usr/share/nginx/html
cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>AWS Infrastructure Automation</title>
  <style>
    :root { --navy: #071d49; --blue: #146eb4; --cyan: #35a7ff; --white: #f8fbff; }
    * { box-sizing: border-box; }
    body { margin: 0; min-height: 100vh; display: grid; place-items: center; font-family: Inter, Segoe UI, Arial, sans-serif; color: var(--white); background: linear-gradient(135deg, var(--navy), #0c4a75); }
    main { width: min(860px, calc(100% - 32px)); text-align: center; padding: 48px 24px; }
    .badge { display:inline-block; border:1px solid rgba(255,255,255,.35); border-radius:999px; padding:8px 14px; background:rgba(255,255,255,.08); }
    h1 { margin:24px 0 8px; font-size:clamp(2rem, 7vw, 4.5rem); line-height:1; }
    h2 { margin:12px 0 28px; color:#9ed6ff; font-weight:500; }
    .status { display:inline-flex; align-items:center; gap:10px; margin-bottom:24px; font-weight:700; }
    .dot { width:12px; height:12px; border-radius:50%; background:#43d787; box-shadow:0 0 18px #43d787; }
    .grid { display:grid; grid-template-columns:repeat(3,1fr); gap:12px; }
    .card { padding:20px 12px; border-radius:14px; background:rgba(255,255,255,.09); border:1px solid rgba(255,255,255,.12); }
    .card strong { display:block; margin-bottom:6px; color:#9ed6ff; }
    footer { margin-top:32px; opacity:.75; font-size:.9rem; }
    @media (max-width:600px) { .grid { grid-template-columns:1fr; } main { padding:32px 12px; } }
  </style>
</head>
<body>
  <main>
    <div class="badge">${project_name}</div>
    <h1>AWS Infrastructure Automation</h1>
    <h2>Terraform + GitHub Actions</h2>
    <div class="status"><span class="dot"></span><span>Deployment Status: Operational</span></div>
    <div class="grid">
      <div class="card"><strong>Compute</strong>Amazon EC2</div>
      <div class="card"><strong>Network</strong>Amazon VPC</div>
      <div class="card"><strong>Automation</strong>Terraform IaC</div>
    </div>
    <footer>Project 03 - AWS DevOps Infrastructure</footer>
  </main>
</body>
</html>
HTML

chown -R nginx:nginx /usr/share/nginx/html
systemctl restart nginx
systemctl is-active --quiet nginx
