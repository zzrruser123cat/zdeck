<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>用户登录</title>
<style>
/* 页面基础样式 - 保留背景图片，优化渐变叠加 */
body {
    font-family: "Inter", "微软雅黑", sans-serif;
    /* 极简低饱和渐变叠加（不抢背景图视觉） */
    background-image: 
        linear-gradient(135deg, rgba(255, 255, 255, 0.75), rgba(249, 250, 251, 0.75)),
        url("./IMG/beijing1.png"); /* 保留背景图片 */
    
    background-size: cover;
    background-position: center;
    background-attachment: fixed;
    background-repeat: no-repeat;
    
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    margin: 0;
    padding: 20px;
}

/* 登录卡片容器 - 极简高级质感 */
.login-container {
    background: rgba(255, 255, 255, 0.98);
    padding: 40px;
    border-radius: 16px;
    box-shadow: 0 4px 24px rgba(0, 0, 0, 0.06); /* 轻量阴影更高级 */
    width: 100%;
    max-width: 400px;
    border: 1px solid #f3f4f6;
}

/* 标题样式 - 极简粗体 */
h2 {
    color: #1f2937;
    text-align: center;
    margin-bottom: 32px;
    font-size: 22px;
    font-weight: 600;
    letter-spacing: -0.2px;
}

/* 错误提示样式 - 极简柔和 */
.error-message {
    color: #dc2626;
    background-color: #fef2f2;
    padding: 12px 16px;
    border-radius: 8px;
    margin-bottom: 24px;
    text-align: center;
    font-size: 14px;
    border: 1px solid #fee2e2;
}

/* 表单元素样式 - 极简无装饰 */
form div {
    margin-bottom: 20px;
}

input[type="text"],
input[type="password"],
select {
    width: 100%;
    padding: 14px 16px;
    border: 1px solid #e5e7eb;
    border-radius: 8px;
    font-size: 15px;
    box-sizing: border-box;
    transition: all 0.2s ease;
    background: #ffffff;
}

input:focus, select:focus {
    outline: none;
    border-color: #3b82f6; /* 低饱和蓝更高级 */
    box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}

/* 登录按钮样式 - 极简扁平渐变 */
input[type="submit"] {
    width: 100%;
    padding: 14px;
    background: linear-gradient(90deg, #3b82f6 0%, #2563eb 100%);
    color: #ffffff;
    border: none;
    border-radius: 8px;
    font-size: 16px;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.2s ease;
    margin-top: 8px;
}

input[type="submit"]:hover {
    background: linear-gradient(90deg, #2563eb 0%, #1d4ed8 100%);
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(59, 130, 246, 0.2);
}

/* 下拉框优化 */
select {
    appearance: none;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' fill='%236b7280' viewBox='0 0 16 16'%3E%3Cpath d='M8 11.5l-6-6 1.5-1.5L8 8.5l4.5-4.5L14 5.5l-6 6z'/%3E%3C/svg%3E");
    background-repeat: no-repeat;
    background-position: right 16px center;
    padding-right: 40px;
}

/* 响应式适配 */
@media (max-width: 480px) {
    .login-container {
        padding: 30px 24px;
    }
    h2 {
        font-size: 20px;
        margin-bottom: 24px;
    }
}
</style>
</head>
<body>
    <div class="login-container">
        <h2>用户登录</h2>
        
        <%
String error = request.getParameter("error");
if (error != null) {
    // 使用 decode 处理 URL 编码的中文
    String decodedError = java.net.URLDecoder.decode(error, "UTF-8");
    out.print("<div class='error-message'>" + decodedError + "</div>");
}
%>

        <form action="LoginServlet" method="post">
            <div>用户名：<input type="text" name="username" required></div>
            <div>密码：<input type="password" name="password" required></div>
            <div>用户类型：
                <select name="user_type">
                    <option value="buyer">买家</option>
                    <option value="seller">卖家</option>
                </select>
            </div>
            <div><input type="submit" value="登录"></div>
            <div style="text-align: center; margin-top: 20px; font-size: 14px;">
    还没有账号？<a href="register.jsp" style="color: #3b82f6; text-decoration: none;">立即注册</a>
            </div>
        </form>
    </div>
</body>
</html>