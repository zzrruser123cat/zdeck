<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
<h1>数据库中有如下图书供选择：</h1>

<%
  ConnData objData=new ConnData();
  objData.getConn();
  String sql="select * from book_info";
  PreparedStatement psmt=objData.getPsmt(sql);
  ResultSet rs=psmt.executeQuery();
   
  while(rs.next())
  { 
	 
	  %>
   
	  <a href="bookDetails.jsp?bh=<%=rs.getString(2) %>" ><%=rs.getString(3)%></a> &nbsp;&nbsp;&nbsp;
	作者：<%=rs.getString(10)%><br>
	
	  <%
	   }
  
  rs.close();
  objData.close();
%>
   
</body>
</html>