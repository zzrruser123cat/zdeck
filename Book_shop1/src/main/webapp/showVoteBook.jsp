<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.object.book.Vote" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
<jsp:useBean id="objV" class="com.object.book.Vote" scope="application"> </jsp:useBean>
<jsp:setProperty property="*" name="objV"/>
<%

int [] temp=objV.getTicket();
for(int i=0;i<objV.getBcount();i++)
	out.print(temp[i]+"<br>");

%>
</body>
</html>