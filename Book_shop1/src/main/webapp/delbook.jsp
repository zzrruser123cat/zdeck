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
<form action="runDel.jsp" method="post">
<%

  String del_code=request.getParameter("delcode");
  out.print(del_code+"<br>");
  session.setAttribute("sessDelCode",del_code);
  ConnData objData=new ConnData();
  objData.getConn();
  
  String sql="select * from book_info where book_code=?";
  PreparedStatement psmt=objData.getPsmt(sql);
  psmt.setString(1, del_code);
  ResultSet rs=psmt.executeQuery();
  
 out.print( rs.next()+"<br>");
  out.print("你要删除的书目的信息内容如下：请确认是否要删除"+"<br>");
  out.print("书目编号: "+rs.getString(2)+"<br>");
  out.print("书目名称: "+rs.getString(3)+"<br>");
  out.print("作者姓名: "+rs.getString(10)+"<br>");
  out.print("出版时间: "+rs.getDate("book_date")+"<br>");
  out.print("书目库存: "+rs.getInt("book_count")+"<br>");
  
  out.print("<input type=hidden name=delb value="+del_code+">");
  out.print("<input type=submit value=删除>");
 out.print("<a href=runDel.jsp >删除</a> &nbsp;&nbsp;");
  out.print("<a href=search.jsp >取消</a>");
  
  rs.close();
  %>
  <script>
     k=confirm("确认删除");
  </script>
  <%
  objData.close();
%>
</form>
</body>
</html>