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
<h1>显示书目信息</h1>
数据库中有如下图书：
<form action=showVoteBook.jsp method="post">
<%
  ConnData objData=new ConnData();
  objData.getConn();
  String sql="select * from book_info";
  PreparedStatement psmt=objData.getPsmt(sql);
  ResultSet rs=psmt.executeQuery();
  int i=0;
   while(rs.next())
  { 
	   out.print("<tr><td>"+rs.getInt(1)+"&nbsp;&nbsp;<td>"+rs.getString(2)+"<td>"+rs.getString(3)+"<br>");
		  %>
	  <input type="radio" name="choice" value="<%=i%>" />
	  <%
	  i++;
  }
  
  rs.close();
  objData.close();
%>
<input type="hidden" name="bcount" value="<%=i %>" >
 <br> <input type="submit" value="提交" >
  </form>
</body>
</html>