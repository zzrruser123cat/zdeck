<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%
// 检查卖家登录
Integer sellerId = (Integer)session.getAttribute("user_id");
String userType = (String)session.getAttribute("user_type");
if (sellerId == null || !"seller".equals(userType)) {
    response.sendRedirect("login.jsp?error=请先登录卖家账号");
    return;
}

String productType = request.getParameter("type");
if (productType == null) productType = "books";
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>我的商品</title>
</head>
<body>

<h2>我的商品管理</h2>
<p>卖家：<%= session.getAttribute("username") %></p>

<div>
    <a href="add_product.jsp">添加新商品</a> | 
    <a href="seller_dashboard.jsp">返回卖家中心</a>
</div>

<table border="1" width="100%" style="margin-top: 20px;">
    <tr>
        <th>商品编码</th>
        <th>商品名称</th>
        <th>分类</th>
        <th>价格</th>
        <th>库存</th>
        <th>状态</th>
        <th>操作</th>
    </tr>
<%
ConnData objData = new ConnData();
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    conn = objData.getConn();
    
    if ("books".equals(productType)) {
        String sql = "SELECT * FROM books WHERE merchant_id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, sellerId);
        
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
%>
    <tr>
        <td><%= rs.getString("book_code") %></td>
        <td><%= rs.getString("book_name") %></td>
        <td><%= rs.getString("sub_category") %></td>
        <td><%= rs.getDouble("price") %>元</td>
        <td><%= rs.getInt("stock") %></td>
        <td><%= rs.getString("status") %></td>
        <td>
            <a href="edit_product.jsp?type=books&id=<%= rs.getInt("id") %>">编辑</a>
            <a href="delete_product.jsp?type=books&id=<%= rs.getInt("id") %>" 
               onclick="return confirm('确定删除吗？')">删除</a>
        </td>
    </tr>
<%
        }
    }
    // 其他分类类似
    
} catch (Exception e) {
    out.print("<tr><td colspan='7'>错误：" + e.getMessage() + "</td></tr>");
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    } catch (SQLException e) {
        e.printStackTrace();
    }
}
%>
</table>

</body>
</html>