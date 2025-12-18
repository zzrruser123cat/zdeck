<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>取消订单 - 我的订单</title>
<style>
    .container { max-width: 600px; margin: 50px auto; padding: 20px; background: #fff; border-radius: 8px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    .msg-box { padding: 12px; border-radius: 4px; margin-bottom: 20px; text-align: center; }
    .msg-success { background: #d4edda; color: #155724; }
    .msg-error { background: #f8d7da; color: #721c24; }
    .btn { padding: 10px 20px; background: #4CAF50; color: #fff; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; text-decoration: none; display: inline-block; }
</style>
</head>
<body>
<div class="container">
    <%
    // 1. 检查买家登录状态
    Integer userId = (Integer)session.getAttribute("user_id");
    if (userId == null) {
        out.print("<div class='msg-error'>请先登录</div>");
        return;
    }

    // 2. 获取要取消的订单ID
    String orderIdStr = request.getParameter("order_id");
    if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
        out.print("<div class='msg-error'>订单ID不能为空</div>");
        return;
    }
    int orderId = Integer.parseInt(orderIdStr);

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String msg = "";
    String msgType = "";

    try {
        ConnData objData = new ConnData();
        conn = objData.getConn();
        
        // 3. 校验订单是否属于当前买家，且状态为“待支付”（只有待支付订单可取消）
        String checkSql = "SELECT status FROM orders WHERE id = ? AND buyer_id = ?";
        pstmt = conn.prepareStatement(checkSql);
        pstmt.setInt(1, orderId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();
        
        if (!rs.next()) {
            msg = "订单不存在或无权操作";
            msgType = "error";
        } else {
            String orderStatus = rs.getString("status");
            if (!"待支付".equals(orderStatus)) {
                msg = "只有待支付的订单可以取消";
                msgType = "error";
            } else {
                // 4. 删除订单（利用orders表的ON DELETE CASCADE，自动删除关联的order_items）
                String deleteOrderSql = "DELETE FROM orders WHERE id = ?";
                pstmt = conn.prepareStatement(deleteOrderSql);
                pstmt.setInt(1, orderId);
                int affectedRows = pstmt.executeUpdate();
                
                if (affectedRows > 0) {
                    msg = "订单已成功取消，相关数据已删除";
                    msgType = "success";
                } else {
                    msg = "取消订单失败";
                    msgType = "error";
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        msg = "取消订单出错：" + e.getMessage();
        msgType = "error";
    } finally {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {}
    }
    %>

    <!-- 消息提示 -->
    <div class="msg-box msg-<%= msgType %>"><%= msg %></div>
    
    <!-- 返回我的订单按钮 -->
    <div style="text-align: center; margin-top: 20px;">
        <a href="my_orders.jsp" class="btn">返回我的订单</a>
    </div>
</div>
</body>
</html>