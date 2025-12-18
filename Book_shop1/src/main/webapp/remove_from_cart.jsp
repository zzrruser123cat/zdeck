<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.ShoppingCart, com.object.Product" %>
<%
// 1. 获取购物车
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null) {
    cart = new ShoppingCart();
    session.setAttribute("shopping_cart", cart);
}

// 2. 获取参数并移除商品
String productType = request.getParameter("type");
String productIdStr = request.getParameter("id");
if (productType != null && productIdStr != null) {
    try {
        int productId = Integer.parseInt(productIdStr);
        Product product = new Product();
        product.setId(productId);
        product.setCategory(productType);
        cart.removeItem(product);
    } catch (Exception e) {}
}

// 4. 跳转回购物车（去掉msg参数，不再显示提示）
response.sendRedirect("view_cart.jsp");
%>