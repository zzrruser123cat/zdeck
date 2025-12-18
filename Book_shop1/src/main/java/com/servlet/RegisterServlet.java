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

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        // 获取注册表单参数
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String userType = request.getParameter("user_type");
        String shopName = request.getParameter("shop_name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        // 卖家必须填写店铺名称
        if ("seller".equals(userType) && (shopName == null || shopName.trim().isEmpty())) {
            response.sendRedirect("register.jsp?error=卖家必须填写店铺名称");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        PreparedStatement pstmt2 = null; // 新增：用于查询刚注册的用户
        ResultSet rs = null;
        
        try {
            // 使用你项目的ConnData工具类获取数据库连接
            ConnData objData = new ConnData();
            conn = objData.getConn();
            
            // 插入用户数据到users表
            String sql = "INSERT INTO users (username, password, user_type, shop_name, email, phone) " +
                         "VALUES (?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            pstmt.setString(3, userType);
            pstmt.setString(4, "seller".equals(userType) ? shopName : null);
            pstmt.setString(5, email);
            pstmt.setString(6, phone);
            
            pstmt.executeUpdate();
            
            // === 新增代码：注册成功后立即登录 ===
            // 获取刚插入的用户ID（假设你的users表有自增ID字段）
            String querySql = "SELECT id, username, user_type, shop_name FROM users WHERE username = ?";
            pstmt2 = conn.prepareStatement(querySql);
            pstmt2.setString(1, username);
            rs = pstmt2.executeQuery();
            
            if (rs.next()) {
                // 设置Session（和LoginServlet保持一致）
                HttpSession session = request.getSession();
                session.setAttribute("user_id", rs.getInt("id"));
                session.setAttribute("username", rs.getString("username"));
                session.setAttribute("user_type", rs.getString("user_type"));
                session.setAttribute("shop_name", rs.getString("shop_name"));
                
                // 根据用户类型跳转到不同页面
                if ("seller".equals(userType)) {
                    response.sendRedirect("seller_dashboard.jsp");
                } else {
                    response.sendRedirect("buyer_home.jsp");  // 买家直接进入首页
                }
            } else {
                // 如果查询失败，还是回到登录页
                response.sendRedirect("login.jsp?success=注册成功，请登录");
            }
            
        } catch (SQLException e) {
            // 用户名重复（MySQL错误码1062）
            if (e.getErrorCode() == 1062) {
                response.sendRedirect("register.jsp?error=用户名已存在");
            } else {
                e.printStackTrace();
                response.sendRedirect("register.jsp?error=注册失败，请重试");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=系统错误");
        } finally {
            // 关闭资源
            try {
                if (rs != null) rs.close();
                if (pstmt2 != null) pstmt2.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}