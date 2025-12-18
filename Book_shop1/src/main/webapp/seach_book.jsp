<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<script>
   function del(bcode)
   {
	   window.location.href=encodeURI('delbook.jsp?delcode='+bcode);
   }
</script>
</head>
<body>
<h1>显示书目信息</h1>
数据库中有如下图书：
<table width="800" border="">
<tr><th>序号<th>书目编号<th>作者姓名<td>操作
<%
  ConnData objData=new ConnData();
  objData.getConn();
  String sql="select * from book_info";
  PreparedStatement psmt=objData.getPsmt(sql);
  ResultSet rs=psmt.executeQuery();
  while(rs.next())
  {
	  out.print("<tr><td>"+rs.getInt(1)+"<td>"+rs.getString(2)+"<td>"+rs.getString(3)+"<td><input type='button' value='删除' onclick=del("+rs.getString(2)+")>");
  }
  rs.close();
  objData.close();
%>

</table>
</body>
</html>