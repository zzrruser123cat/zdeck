<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
String userType = (String)session.getAttribute("user_type");
Integer userId = (Integer)session.getAttribute("user_id");

if (userId == null || !"seller".equals(userType)) {
    response.sendRedirect("login.jsp?error=请先登录卖家账号");
    return;
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>卖家管理中心</title>
<style>
    /* 全局重置+基础样式（和买家首页统一） */
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
        font-family: "Inter", "微软雅黑", sans-serif;
    }
    body {
        background: #f8f9fa;
        background-image: 
        padding: 24px;
        min-height: 100vh;
        
        
    }
    /* 容器（和买家首页一致的留白+阴影） */
    .container {
        max-width: 1200px;
        margin: 0 auto;
        background: #ffffff;
        padding: 36px;
        border-radius: 16px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
    }
    /* 顶部欢迎栏 */
    .welcome-header {
        margin-bottom: 40px;
        padding-bottom: 20px;
        border-bottom: 1px solid #f0f0f0;
    }
    .welcome-title {
        color: #1f2937;
        font-size: 28px;
        font-weight: 600;
        margin-bottom: 8px;
        letter-spacing: -0.2px;
    }
    .welcome-desc {
        color: #6b7280;
        font-size: 16px;
        display: flex;
        gap: 20px;
    }
    /* 板块标题（和买家首页分类标题一致） */
    .section-title {
        color: #374151;
        margin: 32px 0 16px;
        font-size: 20px;
        font-weight: 500;
        border-left: 3px solid #D0E4EF;
        padding-left: 12px;
    }
    /* 横版功能卡片（核心样式） */
    .function-card {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 16px 20px;
        background: #ffffff;
        border: 1px solid #f0f0f0;
        border-radius: 12px;
        margin-bottom: 12px;
        transition: all 0.2s ease;
        cursor: pointer;
    }
    .function-card:hover {
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        border-color: #e5e7eb;
        transform: translateY(-2px);
    }
    .card-left {
        display: flex;
        align-items: center;
        gap: 16px;
    }
    .card-icon {
        width: 48px;
        height: 48px;
        border-radius: 8px;
        background: #eff6ff;
        display: flex;
        align-items: center;
        justify-content: center;
        color: #3b82f6;
        font-size: 20px;
    }
    .card-text {
        font-size: 16px;
        font-weight: 500;
        color: #1f2937;
    }
    .card-right {
        color: #9ca3af;
        font-size: 18px;
    }
    /* 按钮样式（复用买家首页的按钮风格） */
    .cssbuttons-io-button {
        background: #F7CCC6; 
        color: white;
        font-family: inherit;
        padding: 0.35em;
        padding-left: 1.2em;
        font-size: 15px;
        font-weight: 500;
        border-radius: 0.9em;
        border: none;
        letter-spacing: 0.05em;
        display: inline-flex;
        align-items: center;
        box-shadow: inset 0 0 1.6em -0.6em #DDEFBB;
        overflow: hidden;
        position: relative;
        height: 2.8em;
        padding-right: 3.3em;
        cursor: pointer;
        text-decoration: none; /* 清除a标签下划线 */
        margin-top: 30px;
    }
    .cssbuttons-io-button .icon {
        background: white;
        margin-left: 1em;
        position: absolute;
        display: flex;
        align-items: center;
        justify-content: center;
        height: 2.2em;
        width: 2.2em;
        border-radius: 0.7em;
        box-shadow: 0.1em 0.1em 0.6em 0.2em #DDEFBB;
        right: 0.3em;
        transition: all 0.3s;
    }
    .cssbuttons-io-button:hover .icon {
        width: calc(100% - 0.6em);
    }
    .cssbuttons-io-button .icon svg {
        width: 1.1em;
        transition: transform 0.3s;
        color: #2563eb;
    }
    .cssbuttons-io-button:hover .icon svg {
        transform: translateX(0.1em);
    }
    .cssbuttons-io-button:active .icon {
        transform: scale(0.95);
    }
    /* 响应式适配 */
    @media (max-width: 768px) {
        .container {
            padding: 20px;
        }
        .welcome-title {
            font-size: 24px;
        }
        .section-title {
            font-size: 18px;
        }
        .function-card {
            padding: 12px 16px;
        }
        .card-icon {
            width: 40px;
            height: 40px;
            font-size: 18px;
        }
        .card-text {
            font-size: 14px;
        }
    }
</style>
<!-- 引入图标（可选，也可以用文字替代） -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <!-- 顶部欢迎栏 -->
        <div class="welcome-header">
            <h1 class="welcome-title">卖家管理中心</h1>
            <div class="welcome-desc">
                <span>用户名：<%= session.getAttribute("username") %></span>
                <span>店铺：<%= session.getAttribute("shop_name") %></span>
            </div>
        </div>

        <!-- 商品管理板块 -->
        <h2 class="section-title">商品管理</h2>
        <!-- 发布新商品卡片 -->
        <a href="add_product.jsp" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-plus"></i>
                    </div>
                    <div class="card-text">发布新商品</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>
        <!-- 管理图书卡片 -->
        <a href="manage_products.jsp?type=books" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-book"></i>
                    </div>
                    <div class="card-text">管理图书</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>
        <!-- 管理数码产品卡片 -->
        <a href="manage_products.jsp?type=electronics" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-mobile-alt"></i>
                    </div>
                    <div class="card-text">管理数码产品</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>
        <!-- 管理食品饮料卡片 -->
        <a href="manage_products.jsp?type=food" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-apple-alt"></i>
                    </div>
                    <div class="card-text">管理食品饮料</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>
        <!-- 管理美妆个护卡片 -->
        <a href="manage_products.jsp?type=beauty" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-spray-can"></i>
                    </div>
                    <div class="card-text">管理美妆个护</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>
        <!-- 管理运动户外卡片 -->
        <a href="manage_products.jsp?type=sports" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-bicycle"></i>
                    </div>
                    <div class="card-text">管理运动户外</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>

        <!-- 订单管理板块 -->
        <h2 class="section-title">订单管理</h2>
        <!-- 查看我的订单卡片 -->
        <a href="seller_orders.jsp" style="text-decoration: none;">
            <div class="function-card">
                <div class="card-left">
                    <div class="card-icon">
                        <i class="fas fa-file-invoice"></i>
                    </div>
                    <div class="card-text">查看我的订单</div>
                </div>
                <div class="card-right">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
        </a>

        <!-- 退出登录按钮（复用买家首页按钮风格） -->
        <a href="logout.jsp" class="cssbuttons-io-button">
            退出登录
            <div class="icon">
                <svg
                    height="24"
                    width="24"
                    viewBox="0 0 24 24"
                    xmlns="http://www.w3.org/2000/svg"
                >
                    <path d="M0 0h24v24H0z" fill="none"></path>
                    <path
                        d="M16.172 11l-5.364-5.364 1.414-1.414L20 12l-7.778 7.778-1.414-1.414L16.172 13H4v-2z"
                        fill="currentColor"
                    ></path>
                </svg>
            </div>
        </a>
    </div>
</body>
</html>