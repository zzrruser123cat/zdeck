<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<%@ page import="com.object.Product,com.object.ShoppingCart" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
if (userId == null) {
    response.sendRedirect("login.jsp?error=请先登录");
    return;
}

// 获取表单参数
String productType = request.getParameter("product_type");
String productIdStr = request.getParameter("product_id");
String productName = request.getParameter("product_name");
String priceStr = request.getParameter("product_price");
String quantityStr = request.getParameter("quantity");

if (productType == null || productIdStr == null) {
    response.sendRedirect("browse_products.jsp");
    return;
}

int productId = Integer.parseInt(productIdStr);
int quantity = Integer.parseInt(quantityStr);
double price = Double.parseDouble(priceStr);

// 创建商品对象
Product product = new Product();
product.setId(productId);
product.setProductName(productName);
product.setPrice(price);
product.setCategory(productType);

// 从session获取购物车，如果没有则创建
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null) {
    cart = new ShoppingCart();
    session.setAttribute("shopping_cart", cart);
}

// 添加商品到购物车
cart.addItem(product, quantity);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>添加到购物车 - 成功</title>
<style>
    /* 全局样式重置+基础风格 */
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
        font-family: "Inter", "微软雅黑", sans-serif;
    }
    body {
        background-color: #f8f9fa;
        color: #333;
        line-height: 1.6;
        padding: 40px 0;
    }
    /* 容器：居中+留白+轻微阴影 */
    .container {
        max-width: 800px;
        margin: 0 auto;
        background: #ffffff;
        padding: 36px;
        border-radius: 12px;
        box-shadow: 0 2px 15px rgba(0, 0, 0, 0.05);
    }
    /* 面包屑导航 */
    .breadcrumbs {
        font-size: 14px;
        color: #666;
        margin-bottom: 20px;
    }
    .breadcrumbs a {
        color: #4CAF50;
        text-decoration: none;
    }
    .breadcrumbs a:hover {
    color: #45a049;     /* 鼠标悬浮时，绿色加深 */
    text-decoration: underline; /* 悬浮显示下划线，提示可点击 */
}
    /* 成功提示 */
    .success-tip {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 16px;
        background-color: #f0fdf4;
        color: #166534;
        border-radius: 8px;
        margin-bottom: 30px;
        border: 1px solid #dcfce7;
    }
    .success-tip .icon {
        font-size: 24px;
    }
    .success-tip .text {
        font-size: 16px;
        font-weight: 500;
    }
    /* 新增商品信息卡片 */
    .product-card {
        padding: 20px;
        border: 1px solid #eee;
        border-radius: 8px;
        margin-bottom: 30px;
    }
    .product-card h3 {
        font-size: 18px;
        margin-bottom: 15px;
        color: #2d3748;
        font-weight: 600;
    }
    .product-card .info-row {
        display: flex;
        justify-content: space-between;
        padding: 8px 0;
        border-bottom: 1px solid #f7f7f7;
    }
    .product-card .info-label {
        color: #666;
    }
    .product-card .info-value {
        font-weight: 500;
        color: #2d3748;
    }
    .product-card .subtotal {
        color: #e53e3e;
        font-size: 16px;
    }
    /* 购物车汇总 */
    .cart-summary {
        margin: 25px 0;
        padding: 16px;
        background-color: #fafafa;
        border-radius: 8px;
        text-align: right;
    }
    .cart-summary p {
        font-size: 15px;
        color: #666;
        margin-bottom: 8px;
    }
    .cart-summary .total-amount {
        font-size: 18px;
        font-weight: bold;
        color: #e53e3e;
    }
    /* 购物车商品表格 */
    table {
        width: 100%;
        border-collapse: collapse;
        margin: 20px 0 30px;
    }
    th {
        background-color: #f8f9fa;
        padding: 12px 15px;
        text-align: left;
        font-weight: 500;
        color: #666;
        border-bottom: 2px solid #eee;
    }
    td {
        padding: 15px;
        border-bottom: 1px solid #f7f7f7;
        vertical-align: middle;
    }
    tr:hover td {
        background-color: #fafafa;
    }
    .table-total {
        background-color: #f8f9fa;
        font-weight: 600;
    }
    /* 操作按钮组 */
    .action-buttons {
        display: flex;
        gap: 12px;
        flex-wrap: wrap;
        margin: 30px 0;
    }
    .action-buttons a {
        padding: 10px 20px;
        border-radius: 8px;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
        transition: all 0.2s;
        text-align: center;
        flex: 1;
        min-width: 120px;
    }
    .action-buttons .btn-primary {
        background-color: #ff624c;
        color: white;
    }
    .action-buttons .btn-primary:hover {
        background-color: #ff9b80;
    }
    .action-buttons .btn-secondary {
        background-color: #f7fafc;
        color: #4a5568;
        border: 1px solid #e2e8f0;
    }
    .action-buttons .btn-secondary:hover {
        background-color: #edf2f7;
    }
    .action-buttons .btn-success {
        background-color: #8cc269;
        color: white;
    }
    .action-buttons .btn-success:hover {
        background-color: #c4dbc4;
    }
    /* 底部返回首页按钮 */
    .btn-home {
        display: inline-block;
        margin-top: 20px;
        color: #666;
        text-decoration: none;
        font-size: 14px;
    }
    .btn-home:hover {
        color: #4CAF50;
        text-decoration: underline;
    }
</style>
</head>
<body>
    <div class="container">
        <!-- 面包屑导航 -->
        <div class="breadcrumbs">
            <a href="buyer_home.jsp">首页</a> > 
            <a href="browse_products.jsp?category=<%= productType %>">商品列表</a> > 
            添加到购物车
        </div>

        <!-- 成功提示 -->
        <div class="success-tip">
            <div class="icon">✓</div>
            <div class="text">商品已成功添加到购物车！</div>
        </div>

        <!-- 新增商品信息卡片 -->
        <div class="product-card">
            <h3>新增商品信息</h3>
            <div class="info-row">
                <span class="info-label">商品名称：</span>
                <span class="info-value"><%= productName %></span>
            </div>
            <div class="info-row">
                <span class="info-label">购买数量：</span>
                <span class="info-value"><%= quantity %> 件</span>
            </div>
            <div class="info-row">
                <span class="info-label">商品单价：</span>
                <span class="info-value"><%= price %> 元</span>
            </div>
            <div class="info-row">
                <span class="info-label">商品小计：</span>
                <span class="info-value subtotal"><%= String.format("%.2f", price * quantity) %> 元</span>
            </div>
        </div>

        <!-- 购物车汇总 -->
        <div class="cart-summary">
            <p>购物车共有 <%= cart.getCartItems().size() %> 种商品，总计 <%= cart.getTotalItems() %> 件</p>
            <div class="total-amount">购物车总金额：<%= String.format("%.2f", cart.getTotalAmount()) %> 元</div>
        </div>

        <!-- 购物车商品列表 -->
        <h3 style="margin: 20px 0; color: #2d3748; font-weight: 600;">购物车中的商品</h3>
        <table>
            <tr>
                <th>商品名称</th>
                <th>单价</th>
                <th>数量</th>
                <th>小计</th>
            </tr>
            <%
            Iterator<Entry<Product, Integer>> iterator = cart.getCartItems().entrySet().iterator();
            while (iterator.hasNext()) {
                Entry<Product, Integer> entry = iterator.next();
                Product item = entry.getKey();
                int qty = entry.getValue();
                double subtotal = item.getPrice() * qty;
            %>
            <tr>
                <td><%= item.getProductName() %></td>
                <td><%= item.getPrice() %> 元</td>
                <td><%= qty %></td>
                <td><%= String.format("%.2f", subtotal) %> 元</td>
            </tr>
            <%
            }
            %>
            <tr class="table-total">
                <td colspan="3" align="right"><strong>总计：</strong></td>
                <td><strong><%= String.format("%.2f", cart.getTotalAmount()) %> 元</strong></td>
            </tr>
        </table>

        <!-- 操作按钮组 -->
        <div class="action-buttons">
            <a href="product_detail.jsp?type=<%= productType %>&id=<%= productId %>" class="btn-secondary">返回商品详情</a>
            <a href="browse_products.jsp?category=<%= productType %>" class="btn-secondary">继续购物</a>
            <a href="view_cart.jsp" class="btn-success">查看购物车</a>
            <a href="submit_order.jsp" class="btn-primary">去结算</a>
        </div>

        <!-- 返回首页 -->
        <a href="buyer_home.jsp" class="btn-home">← 返回首页</a>
    </div>
</body>
</html>