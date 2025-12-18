<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.book.Book,com.object.book.BookCar" %>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>结算</title>
</head>
<body>
<jsp:useBean id="objAdd" class="com.object.book.BookCar" scope="session"></jsp:useBean>
<%
HashMap<Book,String> car = objAdd.listCar();
double sumMoney = 0;
%>

<h2>结算页面</h2>

<h3>你的购物车：</h3>
<table border="1" >
<tr>
<th>数量</th>
<th>书名</th>
<th>单价</th>
<th>小计</th>
</tr>
<%  
Iterator<Entry<Book,String>> getCar = car.entrySet().iterator();
while(getCar.hasNext()) {
    Entry<Book,String> entry = getCar.next();
    Book item = (Book)entry.getKey();
    String mount = (String)entry.getValue();
    double itemTotal = Integer.parseInt(mount) * item.getPrice();
    sumMoney += itemTotal;
%>
<tr>
<td><%=mount%></td>
<td><%=item.getName()%></td>
<td><%=item.getPrice()%>元</td>
<td><%=itemTotal%>元</td>
</tr>
<% } %>
</table>

<h3>总金额：<%=sumMoney%>元</h3>

<h3>请填写收货信息：</h3>
<form action="order.jsp" method="post">
<p>收货人：<input type="text" name="name" required></p>
<p>电话：<input type="text" name="phone" required></p>
<p>地址：<input type="text" name="address" required></p>
<p>
支付方式：
<select name="payment">
<option value="alipay">支付宝</option>
<option value="wechat">微信</option>
</select>
</p>
<input type="submit" value="提交订单">
<input type="button" value="返回" onclick="history.back()">
</form>

</body>
</html>