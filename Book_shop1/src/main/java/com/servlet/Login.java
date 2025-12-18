package com.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.*;
import java.sql.*;
import com.data.ConnData;
import java.io.*;

/**
 * Servlet implementation class Login
 */
@WebServlet("/Login")
public class Login extends HttpServlet {
    private static final long serialVersionUID = 1L;
       
    public Login() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 设置统一的字符编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        // 2. 获取登录参数
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        // 3. 参数验证
        if(username == null || password == null || 
           username.trim().isEmpty() || password.trim().isEmpty()) {
            // 参数为空，编码后重定向回登录页
            String errorMsg = java.net.URLEncoder.encode("用户名和密码不能为空", "UTF-8");
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=" + errorMsg);
            return;
        }
        
        // 清理空白字符
        username = username.trim();
        password = password.trim();
        
        // 4. 数据库连接和查询
        ConnData objdata = new ConnData();
        objdata.getConn();
        
        String sql = "SELECT id, user_name, user_type, shop_name FROM user_table WHERE user_name=? AND user_password=?";
        PreparedStatement psmt = null;
        ResultSet rs = null;
        
        try {
            psmt = objdata.getPsmt(sql);
            psmt.setString(1, username);
            psmt.setString(2, password);
            rs = psmt.executeQuery();
            
            if(rs.next()) {
                // 5. 登录成功 - 设置Session属性（关键修复部分）
                HttpSession session = request.getSession();
                
                // 设置项目实际需要的属性名（与过滤器和JSP检查保持一致）
                session.setAttribute("user_id", rs.getInt("id"));               // 用户ID
                session.setAttribute("username", rs.getString("user_name"));    // 用户名
                session.setAttribute("user_type", rs.getString("user_type"));   // 用户类型：1=买家, 2=卖家
                
                // 如果是卖家，可能还需要店铺名称
                if("2".equals(rs.getString("user_type"))) {
                    session.setAttribute("shop_name", rs.getString("shop_name"));
                }
                
                // 6. 设置Cookie（可选，按需保留）
                Cookie userCookie = new Cookie("co_user", username);
                Cookie passCookie = new Cookie("co_pass", password);
                userCookie.setMaxAge(24 * 60 * 60);  // 24小时
                passCookie.setMaxAge(24 * 60 * 60);
                response.addCookie(userCookie);
                response.addCookie(passCookie);
                
                // 7. 根据用户类型重定向到不同页面
                String userType = rs.getString("user_type");
                String contextPath = request.getContextPath();
                
                if("2".equals(userType)) {  // 卖家
                    response.sendRedirect(contextPath + "/seller_home.jsp");
                } else if("1".equals(userType)) {  // 买家
                    response.sendRedirect(contextPath + "/browse_products.jsp");
                } else {
                    // 未知用户类型，跳转到默认页面
                    response.sendRedirect(contextPath + "/index.jsp");
                }
                
            } else {
                // 8. 登录失败 - 用户名或密码错误
                String errorMsg = java.net.URLEncoder.encode("用户名或密码错误", "UTF-8");
                response.sendRedirect(request.getContextPath() + "/login.jsp?error=" + errorMsg);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            // 9. 数据库异常处理
            String errorMsg = java.net.URLEncoder.encode("系统错误，请稍后重试", "UTF-8");
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=" + errorMsg);
        } finally {
            // 10. 清理资源
            try {
                if(rs != null) rs.close();
                if(psmt != null) psmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            objdata.close();
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // POST请求也转到doGet处理
        doGet(request, response);
    }
}