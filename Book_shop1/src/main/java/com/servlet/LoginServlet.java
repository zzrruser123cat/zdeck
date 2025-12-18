package com.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.data.ConnData;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String selectedUserType = request.getParameter("user_type"); // 用户选择的类型
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            ConnData objData = new ConnData();
            conn = objData.getConn();
            
            // 修改SQL：只检查用户名和密码，不检查用户类型
            String sql = "SELECT * FROM users WHERE username=? AND password=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                // 获取数据库中的实际用户类型
                String actualUserType = rs.getString("user_type");
                
                // 对比用户选择的类型和数据库中的实际类型
                if (!selectedUserType.equals(actualUserType)) {
                    // 类型不匹配，给出详细提示
                    String errorMessage = String.format(
                        "您选择的用户类型（%s）与账号类型（%s）不匹配！<br>请重新选择正确的用户类型。<br>如果您还没有账号，请<a href='register.jsp' style='color:#3b82f6;'>点击这里注册</a>",
                        getChineseUserType(selectedUserType),
                        getChineseUserType(actualUserType)
                    );
                    response.sendRedirect("login.jsp?error=" + java.net.URLEncoder.encode(errorMessage, "UTF-8"));
                    return;
                }
                
                // 类型匹配，正常登录
                HttpSession session = request.getSession();
                session.setAttribute("user_id", rs.getInt("id"));
                session.setAttribute("username", rs.getString("username"));
                session.setAttribute("user_type", rs.getString("user_type"));
                session.setAttribute("shop_name", rs.getString("shop_name"));
                
                if ("seller".equals(actualUserType)) {
                    response.sendRedirect("seller_dashboard.jsp");
                } else {
                    response.sendRedirect("buyer_home.jsp");
                }
            } else {
                // 用户名或密码错误
                String errorMessage = "用户名或密码错误！<br>如果您还没有账号，请<a href='register.jsp' style='color:#3b82f6;'>点击这里注册</a>";
                response.sendRedirect("login.jsp?error=" + java.net.URLEncoder.encode(errorMessage, "UTF-8"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=系统错误，请稍后重试");
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    /**
     * 将用户类型转换为中文显示
     */
    private String getChineseUserType(String userType) {
        if ("seller".equals(userType)) {
            return "卖家";
        } else if ("buyer".equals(userType)) {
            return "买家";
        }
        return userType;
    }
}