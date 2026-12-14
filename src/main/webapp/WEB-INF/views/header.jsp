<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String ctx = request.getContextPath();
    String currentPage = request.getServletPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediStock | Pharmacy Manager</title>
    <link rel="stylesheet" href="<%=ctx%>/assets/style.css?v=20261214">
</head>

<body class="dark-theme">

<div class="app-wrapper">

    <nav class="top-navbar">

        <a href="<%=ctx%>/dashboard" class="brand">
            <span class="brand-icon">✚</span>
            <span class="brand-text">
                <strong>MediStock</strong>
                <small>PHARMACY MANAGER</small>
            </span>
        </a>

        <div class="top-nav-links">
            <a class="<%=currentPage.equals("/dashboard") ? "active" : ""%>"
               href="<%=ctx%>/dashboard">Dashboard</a>

            <a class="<%=currentPage.equals("/medicines") ? "active" : ""%>"
               href="<%=ctx%>/medicines">Medicines</a>

            <a class="<%=currentPage.equals("/sales") ? "active" : ""%>"
               href="<%=ctx%>/sales">Sales &amp; Billing</a>
        </div>

        <div class="nav-profile">
            <span class="online-dot"></span>
            <span>System Online</span>
            <div class="profile-avatar">A</div>
        </div>

    </nav>

    <main class="main-content">

        <div class="welcome-header">
            <div>
                <span class="eyebrow">PHARMACY OPERATIONS</span>
                <h1>Management Workspace</h1>
            </div>
            <span class="welcome-status">● All systems operational</span>
        </div>

        <div class="content">