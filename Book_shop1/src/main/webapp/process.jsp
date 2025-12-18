<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.data.ConnData,java.sql.*" %>
<%@ page import="com.object.book.Book" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
<% request.setCharacterEncoding("utf-8"); %>
<jsp:useBean id="objB" class="com.object.book.Book" scope="page" />
<jsp:setProperty property="*" name="objB" />

<%
  ConnData objData=new ConnData();
  objData.getConn();  //创建连接对象并未数据Bean中的连接属性赋值
  
    
  String sqlc="select count(*) from book_info";
  PreparedStatement objPsmtC=objData.getPsmt(sqlc);
  ResultSet rs=objPsmtC.executeQuery();
  
  int count=1;
  if(rs.next()) 
	  count=rs.getInt(1);
  
  String sql="insert into book_info values(?,?,?,?,?,?,?,?,?,?)";
  PreparedStatement objPsmt=objData.getPsmt(sql);
  
  objPsmt.setInt(1, count);
  objPsmt.setString(2, objB.getCode());
  objPsmt.setString(3, objB.getName());
  objPsmt.setString(4, objB.getIsbn());
  objPsmt.setInt(5, objB.getCount());
  objPsmt.setFloat(6, objB.getPrice());
  objPsmt.setString(7, objB.getDate());
  objPsmt.setString(8, objB.getPicture());
  objPsmt.setString(9, objB.getPublisher());
  objPsmt.setString(10, objB.getAuthor());
  
  int n=objPsmt.executeUpdate(); //执行添加
  
  if(n>0)
	  out.print("书目信息添加成功");
  else
	  out.print("书目信息添加失败");
  
  objPsmt.close();
  
%>

</body>
</html>