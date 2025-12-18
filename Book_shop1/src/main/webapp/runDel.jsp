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
<%
//String delcode=(String)session.getAttribute("sessDelCode");
String delcode=request.getParameter("delb");
out.print("delcode"+delcode);

ConnData objData=new ConnData();
objData.getConn();

String sql="delete  from book_info where book_code=?";
PreparedStatement psmt=objData.getPsmt(sql);
psmt.setString(1, delcode);

int n=psmt.executeUpdate();
if(n==1)
	out.print("成功删除");
else
	out.print("删除失败");

objData.close();


%>
</body>
</html>