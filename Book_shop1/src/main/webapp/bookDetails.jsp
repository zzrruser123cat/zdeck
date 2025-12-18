<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData,com.object.book.Book" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>图书详情</title>
<script type="text/javascript">
    // 增加购买数量
    function increaseQuantity() {
        var quantityInput = document.getElementsByName("mount")[0];
        var currentValue = parseInt(quantityInput.value);
        quantityInput.value = currentValue + 1;
    }
    
    // 减少购买数量
    function decreaseQuantity() {
        var quantityInput = document.getElementsByName("mount")[0];
        var currentValue = parseInt(quantityInput.value);
        if (currentValue > 1) {
            quantityInput.value = currentValue - 1;
        }
    }
</script>
</head>
<body>
<h1>你要购买的图书详细介绍：</h1>

<form action="addCar.jsp" method="post">
<%
    String getBookCode = request.getParameter("bh");
    ConnData objData = new ConnData();
    objData.getConn();
    String sql = "select * from book_info where book_code=?";
    PreparedStatement psmt = objData.getPsmt(sql);
    psmt.setString(1, getBookCode);
    ResultSet rs = psmt.executeQuery();
    
    if (rs.next()) {
        out.print("书名：" + rs.getString(3) + "<br>");
        out.print("作者：" + rs.getString(10) + "<br>");
        out.print("价格：" + rs.getFloat("book_price") + "<br>");
        
        Book addCar = new Book(
            rs.getString("book_code"), 
            rs.getString(10), 
            rs.getString("book_name"),
            rs.getString("book_isbn"), 
            rs.getString("book_date"),
            rs.getString("book_publisher"),
            rs.getString("book_pic"),
            rs.getInt("book_count"),
            rs.getFloat("book_price")
        );
        
        session.setAttribute("session_buyBook", addCar);
    }
    
    objData.close();
%>
    <input type="hidden" value="<%=getBookCode%>" name="bh">
    购买数量：
    <input type="button" id="bm" value="-" onclick="decreaseQuantity()">
    <input type="text" value="1" name="mount" id="quantity" size="3">
    <input type="button" id="badd" value="+" onclick="increaseQuantity()">
    <br><br>
    <input type="submit" value="加入购物车">
</form>

<script type="text/javascript">
    document.addEventListener('DOMContentLoaded', function() {
        var quantityInput = document.getElementById('quantity');
        quantityInput.addEventListener('change', function() {
            var value = parseInt(this.value);
            if (isNaN(value) || value < 1) {
                this.value = 1;
            }
        });
    });
</script>
</body>
</html>