<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
String orderId = request.getParameter("order_id");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单提交成功</title>
<style>
    body { font-family: Arial, sans-serif; text-align: center; margin-top: 50px; }
    .success-icon { font-size: 80px; color: #4CAF50; }
    .order-id { font-size: 24px; color: #333; margin: 20px 0; }
    .info { max-width: 600px; margin: 30px auto; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }
</style>
</head>
<body>
    <div class="success-icon">✓</div>
    <h1>订单提交成功！</h1>
    
    <div class="order-id">
        订单号：<strong><%= orderId %></strong>
    </div>
    
    <div class="info">
        <p>感谢您的购买！订单已成功提交。</p>
        <p>我们将在24小时内处理您的订单。</p>
        <p>您可以在"<a href="my_orders.jsp">我的订单</a>"中查看订单状态。</p>
    </div>
    
    <div style="margin-top: 30px;">
        <a href="buyer_home.jsp" style="padding: 10px 20px; background-color: #4CAF50; color: white; text-decoration: none;">返回首页</a>
        <a href="my_orders.jsp" style="padding: 10px 20px; margin-left: 20px; background-color: #2196F3; color: white; text-decoration: none;">查看我的订单</a>
    </div>
</body>
</html>