<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.book.Book,com.object.book.BookCar" %>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
<jsp:useBean id="objAdd" class="com.object.book.BookCar" scope="session"></jsp:useBean>
<%
String getAmount=request.getParameter("mount");
String getBh=request.getParameter("bh");

Book addB=(Book)session.getAttribute("session_buyBook");

//HashMap<String,Book> car=new HashMap<String,Book>();

HashMap<Book,String> car=new HashMap<Book,String>();

objAdd.setBookAmount(getAmount);
objAdd.setBookCode(getBh);

objAdd.addCar(addB);
car=objAdd.listCar();

out.print("<br>"+"你的购物车中有：");
out.print(car.size()+"种商品"+"<br>");
%>
购物车中的商品如下
<table  width="500" border="">
<tr>
<th align=left>数量</th>
<th align=left>书名</th>
<th align=left>价格</th>
</tr>
<%  
   /* Iterator <Entry<String,Book>> getCar= car.entrySet().iterator();
    double sumMoney=0;
    while (getCar.hasNext())
    	
    {
      Entry<String,Book> entry=getCar.next();
    	Book item = (Book)entry.getValue();
    	String mount=(String)entry.getKey();
  */
  Iterator <Entry<Book,String>> getCar=car.entrySet().iterator();
  
  double sumMoney=0;
  while(getCar.hasNext())
  {
	  Entry<Book,String> entry=getCar.next();
	  Book item=(Book)entry.getKey();
	  String mount=(String)entry.getValue();
  
      %>
     
 <tr><td><%=mount%><td><%=item.getName()%><td><%=item.getPrice()%>
 
  <%
     sumMoney=sumMoney+Integer.parseInt(mount)*item.getPrice();
  }
    
   
  %>
  </table>
  你的总花费是:<%=sumMoney%><br> 
  <a  href="showBook.jsp" >还想再买点</a><br>
  <a  href="jieshuan.jsp">去结算</a>
</body>
</html>