<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单支付 - <%= request.getParameter("order_id") %></title>
<style>
    /* 保留之前的美化样式 */
    .container { max-width: 600px; margin: 50px auto; padding: 20px; background: #fff; border-radius: 8px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
    .pay-method { margin: 30px 0; padding: 20px; border: 1px solid #eee; border-radius: 4px; }
    .pay-title { font-size: 18px; font-weight: bold; margin-bottom: 15px; }
    .form-group { margin-bottom: 15px; }
    .form-group label { display: block; margin-bottom: 5px; color: #666; }
    .form-group input { width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px; }
    .btn { padding: 10px 20px; background: #4CAF50; color: #fff; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
    .tip { color: #f60; margin-top: 10px; font-size: 14px; }
    .qr-code { text-align: center; margin: 20px 0; }
    .qr-code img { width: 200px; height: 200px; }
    .msg-box { padding: 12px; border-radius: 4px; margin-bottom: 20px; text-align: center; }
    .msg-success { background: #d4edda; color: #155724; }
    .msg-error { background: #f8d7da; color: #721c24; }
</style>
</head>
<body>
<div class="container">
    <%
    // 检查买家登录
    Integer userId = (Integer)session.getAttribute("user_id");
    if (userId == null) {
        out.print("<div class='msg-error'>请先登录</div>");
        return;
    }

    // 获取订单ID
    String orderIdStr = request.getParameter("order_id");
    if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
        out.print("<div class='msg-error'>订单ID不能为空</div>");
        return;
    }
    int orderId = Integer.parseInt(orderIdStr);

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String paymentMethod = "";
    String currentStatus = "待支付";
    String msg = "";
    String msgType = "";

    try {
        ConnData objData = new ConnData();
        conn = objData.getConn();
        
        // 查询订单的支付方式和当前状态（无论是否提交，都重新查最新状态）
        String orderSql = "SELECT payment_method, status FROM orders WHERE id = ? AND buyer_id = ?";
        pstmt = conn.prepareStatement(orderSql);
        pstmt.setInt(1, orderId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();
        
        if (!rs.next()) {
            msg = "订单不存在或无权操作";
            msgType = "error";
        } else {
            paymentMethod = rs.getString("payment_method");
            currentStatus = rs.getString("status");
            rs.close();
            pstmt.close();

            // 处理支付提交（点击“确认支付”后）
            if ("POST".equals(request.getMethod())) {
                if (!"待支付".equals(currentStatus)) {
                    msg = "该订单无需支付";
                    msgType = "error";
                } else {
                    // 1. 更新订单状态为“已支付”
                    String updateOrderSql = "UPDATE orders SET status = '已支付' WHERE id = ?";
                    pstmt = conn.prepareStatement(updateOrderSql);
                    pstmt.setInt(1, orderId);
                    pstmt.executeUpdate();
                    pstmt.close();
                    
                    // 2. 更新订单项状态为“待处理”
                    String updateItemsSql = "UPDATE order_items SET item_status = '待处理' WHERE order_id = ?";
                    pstmt = conn.prepareStatement(updateItemsSql);
                    pstmt.setInt(1, orderId);
                    pstmt.executeUpdate();
                    
                    // 重新查询最新状态
                    pstmt = conn.prepareStatement(orderSql);
                    pstmt.setInt(1, orderId);
                    pstmt.setInt(2, userId);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        currentStatus = rs.getString("status");
                    }
                    msg = "支付成功！卖家将尽快处理订单";
                    msgType = "success";
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        msg = "支付失败：" + e.getMessage();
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
    <% if (!msg.isEmpty()) { %>
        <div class="msg-box msg-<%= msgType %>"><%= msg %></div>
    <% } %>

    <h1>订单支付</h1>
    <p>订单ID：<%= orderId %></p>
    <p>当前状态：<span style="color: #4CAF50; font-weight: bold;"><%= currentStatus %></span></p>

    <% if ("已支付".equals(currentStatus)) { %>
        <div style="text-align: center; margin: 30px 0;">
            <p style="font-size: 16px; color: #333;">您已完成支付，可返回订单列表查看进度</p>
            <a href="my_orders.jsp" class="btn" style="margin-top: 10px;">返回我的订单</a>
        </div>
    <% } else { %>
        <div class="pay-method">
            <% if ("支付宝".equals(paymentMethod)) { %>
                <div class="pay-title">支付宝支付</div>
                <div class="qr-code">
                    <img src="IMG/alipay_qr.jpg" alt="支付宝收款码">
                    <p>请用支付宝扫描二维码支付</p>
                </div>
            <% } else if ("微信支付".equals(paymentMethod)) { %>
                <div class="pay-title">微信支付</div>
                <div class="qr-code">
                    <img src="IMG/wechat_qr.jpg" alt="微信收款码">
                    <p>请用微信扫描二维码支付</p>
                </div>
            <% } else if ("银行转账".equals(paymentMethod)) { %>
                <div class="pay-title">银行转账</div>
                <form method="post">
                    <div class="form-group">
                        <label>银行卡号</label>
                        <input type="text" name="bank_card" placeholder="请输入银行卡号" required>
                    </div>
                    <div class="form-group">
                        <label>支付密码</label>
                        <input type="password" name="bank_pwd" placeholder="请输入支付密码" required>
                    </div>
                    <button type="submit" class="btn">确认转账</button>
                </form>
            <% } else if ("货到付款".equals(paymentMethod)) { %>
                <div class="pay-title">货到付款</div>
                <p class="tip">无需线上支付，商品送达后当面付款即可</p>
                <form method="post">
                    <button type="submit" class="btn">确认货到付款</button>
                </form>
            <% } %>
        </div>

        <!-- 所有支付方式都显示“确认支付”按钮（模拟支付） -->
        <% if (!"货到付款".equals(paymentMethod)) { %>
            <form method="post" style="margin-top: 20px;">
                <button type="submit" class="btn">确认已完成支付</button>
            </form>
        <% } %>
    <% } %>
</div>
</body>
</html>