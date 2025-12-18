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

// 从session获取购物车
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null || cart.getCartItems().isEmpty()) {
    response.sendRedirect("view_cart.jsp?error=购物车为空");
    return;
}

HashMap<Product, Integer> cartItems = cart.getCartItems();
double sumMoney = cart.getTotalAmount();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>结算</title>
</head>
<body>
<h2>结算页面</h2>

<h3>你的购物车：</h3>
<table border="1" width="600">
<tr>
    <th>数量</th>
    <th>商品名称</th>
    <th>单价</th>
    <th>小计</th>
</tr>

<%
Iterator<Entry<Product, Integer>> getCar = cartItems.entrySet().iterator();
while (getCar.hasNext()) {
    Entry<Product, Integer> entry = getCar.next();
    Product item = entry.getKey();
    String mount = entry.getValue().toString();
    double itemTotal = item.getPrice() * Integer.parseInt(mount);
%>
<tr>
    <td><%= mount %></td>
    <td><%= item.getProductName() %></td>
    <td><%= item.getPrice() %>元</td>
    <td><%= itemTotal %>元</td>
</tr>
<%
}
%>

<tr>
    <td colspan="3" align="right"><strong>总金额：</strong></td>
    <td><strong><%= sumMoney %>元</strong></td>
</tr>
</table>

<h3>请填写收货信息：</h3>
<form action="submit_order.jsp" method="post">
    <p>收货人：<input type="text" name="receiver_name" required></p>
    <p>电话：<input type="text" name="receiver_phone" required></p>
    <p>地址：<input type="text" name="shipping_address" required></p>
    <p>支付方式：
        <select name="payment_method">
            <option value="alipay">支付宝</option>
            <option value="wechat">微信</option>
            <option value="bank">银行卡</option>
        </select>
    </p>
    <input type="hidden" name="total_amount" value="<%= sumMoney %>">
    <input type="submit" value="提交订单">
    <input type="button" value="返回" onclick="history.back()">
</form>

</body>
</html>