<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<%@ page import="com.object.Product,com.object.ShoppingCart,com.data.ConnData,java.sql.*" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
if (userId == null) {
    // 如果有中文，也要编码
    response.sendRedirect("login.jsp?error=" + java.net.URLEncoder.encode("请先登录", "UTF-8"));
    return;
}

// 从session获取购物车
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null) {
    cart = new ShoppingCart();
    session.setAttribute("shopping_cart", cart);
}

HashMap<Product, Integer> cartItems = cart.getCartItems();
double sumMoney = cart.getTotalAmount();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>我的购物车</title>
<style>
    body {
        font-family: Arial, sans-serif;
        margin: 0;
        background-color: #f5f5f5;
        padding: 20px 0;
    }
    .container {
        max-width: 1200px;
        margin: 0 auto;
        background: white;
        padding: 20px;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
    }
    /* 面包屑导航 */
    .breadcrumbs {
        color: #666;
        font-size: 14px;
        margin-bottom: 15px;
    }
    .breadcrumbs a {
        color: #4CAF50;
        text-decoration: none;
    }
    h1 {
        color: #333;
        border-bottom: 2px solid #4CAF50;
        padding-bottom: 10px;
        margin-bottom: 20px;
    }
    /* 购物车表格样式 */
    table {
        width: 100%;
        border-collapse: collapse;
        margin: 20px 0;
        font-size: 14px;
    }
    th, td {
        padding: 15px 12px;
        text-align: left;
        border-bottom: 1px solid #eee;
    }
    th {
        background-color: #f8f9fa;
        font-weight: 500;
        color: #666;
    }
    /* 商品图片样式 */
    .product-img {
        width: 80px;
        height: 80px;
        object-fit: cover;
        border-radius: 6px;
        border: 1px solid #eee;
    }
    .product-info {
        display: inline-block;
        margin-left: 15px;
        vertical-align: middle;
    }
    .product-info .name {
        font-weight: 500;
        color: #333;
        margin-bottom: 5px;
    }
    .product-info .desc {
        color: #999;
        font-size: 12px;
    }
    /* 小计/总计样式 */
    .subtotal, .total-price {
        color: #e53e3e;
        font-weight: 500;
    }
    /* 操作按钮（删除） */
    .delete-btn {
        color: #999;
        cursor: pointer;
        transition: color 0.2s;
    }
    .delete-btn:hover {
        color: #e53e3e;
    }
    /* 底部操作栏 */
    .cart-footer {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 20px;
        padding-top: 20px;
        border-top: 1px solid #eee;
    }
    .batch-actions {
        color: #666;
        font-size: 14px;
    }
    .batch-actions a {
        color: #666;
        text-decoration: none;
        margin-left: 15px;
    }
    .batch-actions a:hover {
        color: #e53e3e;
    }
    .total-wrap {
        text-align: right;
    }
    .total-wrap .total-text {
        font-size: 16px;
        color: #666;
        margin-right: 10px;
    }
    .total-wrap .total-price {
        font-size: 22px;
        font-weight: bold;
        color: #e53e3e;
    }
    .checkout-btn {
        display: inline-block;
        padding: 12px 30px;
        background-color: #e53e3e;
        color: white;
        text-decoration: none;
        border-radius: 4px;
        font-size: 16px;
        font-weight: 500;
        margin-left: 20px;
        vertical-align: middle;
    }
    .empty-cart {
        text-align: center;
        padding: 60px 0;
        color: #666;
    }
    .empty-cart p {
        margin-bottom: 20px;
        font-size: 16px;
    }
    .empty-cart a {
        display: inline-block;
        padding: 10px 20px;
        background-color: #2196F3;
        color: white;
        text-decoration: none;
        border-radius: 4px;
    }
</style>
</head>
<body>
<div class="container">
    <!-- 面包屑导航 -->
    <div class="breadcrumbs">
        <a href="buyer_home.jsp">首页</a> > 购物车
    </div>

    <h1>我的购物车</h1>
    
    <%
    if (cartItems.isEmpty()) {
    %>
        <div class="empty-cart">
            <p>购物车是空的</p>
            <a href="browse_products.jsp">去逛逛</a>
        </div>
    <%
    } else {
    %>
    
    <table>
        <tr>
            <!-- 去掉全选列 -->
            <th>商品信息</th>
            <th>单价</th>
            <th>数量</th>
            <th>小计</th>
            <th>操作</th>
        </tr>
    
    <%
    Iterator<Entry<Product, Integer>> getCar = cartItems.entrySet().iterator();
    while (getCar.hasNext()) {
        Entry<Product, Integer> entry = getCar.next();
        Product item = entry.getKey();
        int quantity = entry.getValue();
        double itemTotal = item.getPrice() * quantity;
        String productType = item.getCategory();
        int productId = item.getId();
        
        // 查询商品图片
        String imagePath = "IMG/default_product.jpg";
        ConnData objData = new ConnData();
        objData.getConn();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "";
            if ("books".equals(productType)) sql = "SELECT image FROM books WHERE id=?";
            else if ("electronics".equals(productType)) sql = "SELECT image FROM electronics WHERE id=?";
            else if ("food_drinks".equals(productType)) sql = "SELECT image FROM food_drinks WHERE id=?";
            else if ("beauty_care".equals(productType)) sql = "SELECT image FROM beauty_care WHERE id=?";
            else if ("sports_outdoor".equals(productType)) sql = "SELECT image FROM sports_outdoor WHERE id=?";
            
            if (!sql.isEmpty()) {
                pstmt = objData.getPsmt(sql);
                pstmt.setInt(1, productId);
                rs = pstmt.executeQuery();
                if (rs.next()) {
                    String dbImage = rs.getString("image");
                    if (dbImage != null && !dbImage.trim().isEmpty()) imagePath = dbImage;
                }
            }
        } catch (Exception e) {} finally {
            try { if (rs != null) rs.close(); if (pstmt != null) pstmt.close(); objData.close(); } catch (Exception e) {}
        }
    %>
    
        <tr>
            <td>
                <img src="<%= imagePath %>" class="product-img" alt="<%= item.getProductName() %>">
                <div class="product-info">
                    <div class="name"><%= item.getProductName() %></div>
                    <div class="desc">
                        <% 
                        String desc = item.getDescription();
                        out.print(desc == null ? "暂无描述" : (desc.length()>20 ? desc.substring(0,20)+"..." : desc));
                        %>
                    </div>
                </div>
            </td>
            <td>¥<%= item.getPrice() %></td>
            <td><%= quantity %></td>
            <td class="subtotal">¥<%= String.format("%.2f", itemTotal) %></td>
            <td>
                <a href="remove_from_cart.jsp?type=<%= productType %>&id=<%= productId %>" class="delete-btn" onclick="return confirm('确定删除吗？')">🗑️</a>
            </td>
        </tr>
    
    <%
    }
    %>
    </table>

    <div class="cart-footer">
        <div class="batch-actions">
            <a href="clear_cart.jsp" onclick="return confirm('确定要清空购物车吗？')">清空购物车</a>
            <a href="browse_products.jsp" style="color:#4CAF50;">继续购物</a>
        </div>
        <div class="total-wrap">
            <span class="total-text">合计：</span>
            <span class="total-price">¥<%= String.format("%.2f", sumMoney) %></span>
            <a href="submit_order.jsp" class="checkout-btn">去结算</a>
        </div>
    </div>
    
    <%
    }
    %>
</div>
</body>
</html>