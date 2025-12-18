<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.book.Book,com.object.book.BookCar" %>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单确认</title>
</head>
<body>
<jsp:useBean id="objAdd" class="com.object.book.BookCar" scope="session"></jsp:useBean>
<%
// 获取购物车信息
HashMap<Book,String> car = objAdd.listCar();

// 获取表单参数
String name = request.getParameter("name");
String phone = request.getParameter("phone");
String address = request.getParameter("address");
String payment = request.getParameter("payment");

// 参数验证
if (name == null || phone == null || address == null || payment == null || car.isEmpty()) {
    response.sendRedirect("jieshuan.jsp");
    return;
}

// 计算总金额
double sumMoney = 0;
Iterator<Entry<Book,String>> getCar = car.entrySet().iterator();
while(getCar.hasNext()) {
    Entry<Book,String> entry = getCar.next();
    Book item = (Book)entry.getKey();
    String mount = (String)entry.getValue();
    sumMoney += Integer.parseInt(mount) * item.getPrice();
}

// 生成随机订单号（日期时间+随机数）
SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMddHHmmss");
String orderId = "DD" + sdf.format(new Date()) + (int)(Math.random()*1000);

// 处理清空购物车的请求
String clearCart = request.getParameter("clearCart");
if ("yes".equals(clearCart)) {
    // 清空购物车
    // 这里假设BookCar类有clearCar方法
    // 如果没有，你可能需要在BookCar类中添加这个方法
    // objAdd.clearCar();
    
    // 或者从session中移除购物车
    session.removeAttribute("objAdd");
    session.removeAttribute("session_buyBook");
}
%>

<h2>订单提交成功！</h2>
<hr>
<h3>订单信息</h3>
<table border="0">
    <tr><td><strong>订单号：</strong></td><td><%=orderId%></td></tr>
    <tr><td><strong>下单时间：</strong></td><td><%=new java.util.Date()%></td></tr>
    <tr><td><strong>订单状态：</strong></td><td><span style="color:blue;">待付款</span></td></tr>
</table>

<hr>
<h3>收货信息</h3>
<table border="0">
    <tr><td>收货人：</td><td><%=name%></td></tr>
    <tr><td>联系电话：</td><td><%=phone%></td></tr>
    <tr><td>收货地址：</td><td><%=address%></td></tr>
    <tr><td>支付方式：</td><td>
        <% 
        if ("alipay".equals(payment)) {
            out.print("<img src='images/alipay.png' width='20' height='20'> 支付宝");
        } else if ("wechat".equals(payment)) {
            out.print("<img src='images/wechat.png' width='20' height='20'> 微信支付");
        } else {
            out.print(payment);
        }
        %>
    </td></tr>
</table>

<hr>
<h3>商品清单</h3>
<table border="1" width="100%">
<tr>
    <th width="10%">序号</th>
    <th width="35%">商品名称</th>
    <th width="15%">单价(元)</th>
    <th width="15%">数量</th>
    <th width="15%">小计(元)</th>
</tr>
<%
getCar = car.entrySet().iterator();
int index = 1;
while(getCar.hasNext()) {
    Entry<Book,String> entry = getCar.next();
    Book item = (Book)entry.getKey();
    String mount = (String)entry.getValue();
    double itemTotal = Integer.parseInt(mount) * item.getPrice();
%>
<tr align="center">
    <td><%=index++%></td>
    <td align="left"><%=item.getName()%></td>
    <td><%=item.getPrice()%></td>
    <td><%=mount%></td>
    <td><%=String.format("%.2f", itemTotal)%></td>
</tr>
<% } %>
<tr>
    <td colspan="4" align="right"><strong>订单总额：</strong></td>
    <td align="center" style="color:red;font-weight:bold;">
        <%=String.format("%.2f", sumMoney)%>元
    </td>
</tr>
</table>

<hr>
<h3>支付提示</h3>
<%
if ("alipay".equals(payment)) {
    out.print("<p>请打开支付宝扫描下方二维码完成支付：</p>");
    out.print("<p><img src='images/qr_alipay.png' width='150' height='150'></p>");
} else if ("wechat".equals(payment)) {
    out.print("<p>请打开微信扫描下方二维码完成支付：</p>");
    out.print("<p><img src='images/qr_wechat.png' width='150' height='150'></p>");
}
%>
<p>支付成功后，我们将在24小时内为您发货。</p>

<hr>
<h3>购物车管理</h3>
<%
// 检查购物车是否已清空
if (session.getAttribute("objAdd") == null) {
    out.print("<p style='color:green;'>✓ 购物车已清空</p>");
} else {
%>
<form action="order.jsp" method="post">
    <p>是否清空购物车？</p>
    <input type="hidden" name="name" value="<%=name%>">
    <input type="hidden" name="phone" value="<%=phone%>">
    <input type="hidden" name="address" value="<%=address%>">
    <input type="hidden" name="payment" value="<%=payment%>">
    <input type="hidden" name="clearCart" value="yes">
    <input type="submit" value="清空购物车">
    <span style="color:#666;font-size:12px;">（清空后不影响当前订单）</span>
</form>
<% } %>

<hr>
<h3>操作选项</h3>
<div style="margin-top:20px;">
    <button onclick="window.print()">打印订单</button>
    <button onclick="location.href='showBook.jsp'">继续购物</button>
    <button onclick="location.href='showBook.jsp'">返回首页</button>
</div>

<div style="margin-top:30px;padding:10px;background-color:#f5f5f5;border-left:4px solid #4CAF50;">
    <h4>温馨提示：</h4>
    <ul>
        <li>订单号：<strong><%=orderId%></strong> 请妥善保管，用于查询订单状态</li>
        <li>如需修改订单，请在30分钟内联系客服：400-123-4567</li>
        <li>发货后可在"我的订单"中查看物流信息</li>
        <li>收到商品后如有问题，请在7天内联系客服处理</li>
    </ul>
</div>

</body>
</html>