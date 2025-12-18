<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<script>
    // 1. 先跳转登录页（浏览器立即执行）
    window.location.href = "<%= request.getContextPath() %>/login.jsp?msg=已退出登录";
</script>
<%
    // 2. 销毁Session（跳转后后台执行，不影响前端）
    session.invalidate();
    return;
%>