<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Error — CureConnect</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@700;800&family=DM+Sans:wght@400;500&display=swap" rel="stylesheet">
    <style>
        *{margin:0;padding:0;box-sizing:border-box;}
        body{font-family:'DM Sans',sans-serif;background:#f8fafc;display:flex;align-items:center;justify-content:center;min-height:100vh;}
        .container{text-align:center;max-width:500px;padding:40px;}
        h1{font-family:'Sora',sans-serif;font-size:5rem;font-weight:800;color:#0d9488;margin-bottom:8px;}
        h2{font-family:'Sora',sans-serif;font-size:1.4rem;color:#0f172a;margin-bottom:12px;}
        p{color:#64748b;margin-bottom:28px;line-height:1.6;}
        .btn{display:inline-block;padding:11px 24px;background:#0d9488;color:white;border-radius:8px;text-decoration:none;font-weight:600;}
    </style>
</head>
<body>
<div class="container">
    <h1>⚠️</h1>
    <h2>Something went wrong</h2>
    <p>${error != null ? error : 'An unexpected error occurred. Please try again later.'}</p>
    <a href="javascript:history.back()" class="btn" style="margin-right:12px;">← Go Back</a>
    <a href="${pageContext.request.contextPath}/" class="btn" style="background:#1e293b;">Home</a>
</div>
</body>
</html>
