<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.ShoppingCart" %>
<%
// 从session获取购物车（避免移除对象，仅清空内容）
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null) {
    cart = new ShoppingCart();
    session.setAttribute("shopping_cart", cart);
}

// 调用清空方法，保留购物车对象
cart.clearCart();

// 跳转时传英文标识，避免中文编码问题
response.sendRedirect("view_cart.jsp?msg=cart_cleared");
%>