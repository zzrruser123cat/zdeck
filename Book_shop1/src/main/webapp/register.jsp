<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>用户注册</title>
<style>
/* 复用登录页的样式（和login.jsp的style一致） */
body {
    font-family: "Inter", "微软雅黑", sans-serif;
    background-image: 
        linear-gradient(135deg, rgba(255, 255, 255, 0.75), rgba(249, 250, 251, 0.75)),
        url("./IMG/beijing1.png");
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
.login-container {
    background: rgba(255, 255, 255, 0.98);
    padding: 40px;
    border-radius: 16px;
    box-shadow: 0 4px 24px rgba(0, 0, 0, 0.06);
    width: 100%;
    max-width: 400px;
    border: 1px solid #f3f4f6;
}
h2 {
    color: #1f2937;
    text-align: center;
    margin-bottom: 32px;
    font-size: 22px;
    font-weight: 600;
    letter-spacing: -0.2px;
}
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
.success-message {
    color: #059669;
    background-color: #f0fdf4;
    padding: 12px 16px;
    border-radius: 8px;
    margin-bottom: 24px;
    text-align: center;
    font-size: 14px;
    border: 1px solid #dcfce7;
}
form div {
    margin-bottom: 20px;
}
input[type="text"],
input[type="password"],
input[type="email"],
input[type="tel"],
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
    border-color: #3b82f6;
    box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
}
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
select {
    appearance: none;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' fill='%236b7280' viewBox='0 0 16 16'%3E%3Cpath d='M8 11.5l-6-6 1.5-1.5L8 8.5l4.5-4.5L14 5.5l-6 6z'/%3E%3C/svg%3E");
    background-repeat: no-repeat;
    background-position: right 16px center;
    padding-right: 40px;
}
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
        <h2>用户注册</h2>
        
        <%
        String error = request.getParameter("error");
        String success = request.getParameter("success");
        if (error != null) {
            out.print("<div class='error-message'>" + error + "</div>");
        }
        if (success != null) {
            out.print("<div class='success-message'>" + success + "</div>");
        }
        %>

        <form action="RegisterServlet" method="post">
            <div>用户名：<input type="text" name="username" required></div>
            <div>密码：<input type="password" name="password" required></div>
            <div>用户类型：
                <select name="user_type">
                    <option value="buyer">买家</option>
                    <option value="seller">卖家</option>
                </select>
            </div>
            <div>店铺名称（卖家必填）：<input type="text" name="shop_name"></div>
            <div>邮箱：<input type="email" name="email" required></div>
            <div>手机号：<input type="tel" name="phone" required></div>
            <div><input type="submit" value="注册"></div>
        </form>
    </div>
</body>
</html>