<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%@ page import="java.util.*" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
String userType = (String)session.getAttribute("user_type");

if (userId == null) {
    response.sendRedirect("login.jsp?error=请先登录");
    return;
}

// 获取订单状态筛选
String statusFilter = request.getParameter("status");
if (statusFilter == null) {
    statusFilter = "all";
}
%>



<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>我的订单</title>
<style>
    body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
    .container { max-width: 1200px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 5px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    /* 新增头部容器样式，用于布局标题和返回按钮 */
    .header-container {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
    }
    h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; margin: 0; }
    .filter-tabs { margin: 20px 0; display: flex; flex-wrap: wrap; gap: 10px; }
    .filter-tabs a { 
        padding: 8px 16px; text-decoration: none; border-radius: 20px; 
        background-color: #f1f1f1; color: #333; transition: all 0.3s;
    }
    .filter-tabs a.active { background-color: #4CAF50; color: white; }
    .filter-tabs a:hover { background-color: #ddd; }
    .order-card { border: 1px solid #ddd; border-radius: 5px; margin-bottom: 20px; padding: 20px; background-color: #fff; }
    .order-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; padding-bottom: 10px; border-bottom: 1px solid #eee; }
    .order-info { display: flex; gap: 30px; flex-wrap: wrap; }
    .info-item { margin-bottom: 10px; }
    .info-label { color: #666; font-size: 14px; }
    .info-value { font-weight: bold; color: #333; }
    .status { padding: 4px 12px; border-radius: 20px; font-size: 14px; font-weight: bold; }
    .status-pending { background-color: #fff3cd; color: #856404; }
    .status-paid { background-color: #d1ecf1; color: #0c5460; }
    .status-shipped { background-color: #d4edda; color: #155724; }
    .status-completed { background-color: #c3e6cb; color: #155724; }
    .status-cancelled { background-color: #f8d7da; color: #721c24; }
    .order-items { width: 100%; border-collapse: collapse; margin-top: 15px; }
    .order-items th, .order-items td { padding: 10px; border: 1px solid #ddd; text-align: left; }
    .order-items th { background-color: #f2f2f2; }
    .order-total { text-align: right; margin-top: 15px; font-size: 18px; font-weight: bold; color: #f60; }
    .actions { margin-top: 20px; display: flex; gap: 10px; flex-wrap: wrap; }
    .btn { padding: 8px 16px; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-primary { background-color: #4CAF50; color: white; }
    .btn-secondary { background-color: #2196F3; color: white; }
    .btn-danger { background-color: #f44336; color: white; }
    .empty-state { text-align: center; padding: 40px; color: #999; }
</style>
</head>
<body>
<div class="container">
    <!-- 新增头部容器，包含标题和返回首页按钮 -->
    <div class="header-container">
        <h1>我的订单</h1>
        <!-- 返回首页按钮移到右上角 -->
        <a href="buyer_home.jsp" class="btn">返回首页</a>
    </div>
    
    <p>欢迎，<strong><%= session.getAttribute("username") %></strong></p>
    
    <!-- 订单状态筛选 -->
    <div class="filter-tabs">
        <a href="my_orders.jsp?status=all" class="<%= "all".equals(statusFilter) ? "active" : "" %>">全部订单</a>
        <a href="my_orders.jsp?status=待支付" class="<%= "待支付".equals(statusFilter) ? "active" : "" %>">待支付</a>
        <a href="my_orders.jsp?status=已支付" class="<%= "已支付".equals(statusFilter) ? "active" : "" %>">已支付</a>
        <a href="my_orders.jsp?status=已发货" class="<%= "已发货".equals(statusFilter) ? "active" : "" %>">已发货</a>
        <a href="my_orders.jsp?status=已完成" class="<%= "已完成".equals(statusFilter) ? "active" : "" %>">已完成</a>
        <a href="my_orders.jsp?status=已取消" class="<%= "已取消".equals(statusFilter) ? "active" : "" %>">已取消</a>
    </div>
    
    
    
    <%
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    ResultSet itemRs = null;
    
    try {
        ConnData objData = new ConnData();
        conn = objData.getConn();
        
        // 构建查询SQL
        String sql = "SELECT * FROM orders WHERE buyer_id = ? ";
        if (!"all".equals(statusFilter)) {
            sql += " AND status = ? ";
        }
        sql += " ORDER BY created_at DESC";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        if (!"all".equals(statusFilter)) {
            pstmt.setString(2, statusFilter);
        }
        
        rs = pstmt.executeQuery();
        
        int orderCount = 0;
        while (rs.next()) {
            orderCount++;
            int orderId = rs.getInt("id");
            String orderNumber = rs.getString("order_number");
            String status = rs.getString("status");
            double totalAmount = rs.getDouble("total_amount");
            String createdAt = rs.getString("created_at");
            
            // 获取状态对应的CSS类
            String statusClass = "";
            switch(status) {
                case "待支付": statusClass = "status-pending"; break;
                case "已支付": statusClass = "status-paid"; break;
                case "已发货": statusClass = "status-shipped"; break;
                case "已完成": statusClass = "status-completed"; break;
                case "已取消": statusClass = "status-cancelled"; break;
            }
    %>
    
    <div class="order-card">
        <div class="order-header">
            <div>
                <h3 style="margin: 0; color: #333;">订单号：<%= orderNumber %></h3>
                <p style="margin: 5px 0 0 0; color: #666; font-size: 14px;">下单时间：<%= createdAt %></p>
            </div>
            <span class="status <%= statusClass %>"><%= status %></span>
        </div>
        
        <div class="order-info">
            <div class="info-item">
                <div class="info-label">收货人</div>
                <div class="info-value"><%= rs.getString("receiver_name") %></div>
            </div>
            <div class="info-item">
                <div class="info-label">联系电话</div>
                <div class="info-value"><%= rs.getString("receiver_phone") %></div>
            </div>
            <div class="info-item">
                <div class="info-label">收货地址</div>
                <div class="info-value"><%= rs.getString("receiver_address") %></div>
            </div>
            <div class="info-item">
                <div class="info-label">支付方式</div>
                <div class="info-value"><%= rs.getString("payment_method") %></div>
            </div>
        </div>
        
        <!-- 订单商品明细 -->
        <table class="order-items">
            <thead>
                <tr>
                    <th>商品名称</th>
                    <th>卖家</th>
                    <th>单价</th>
                    <th>数量</th>
                    <th>小计</th>
                    <th>状态</th>
                </tr>
            </thead>
            <tbody>
                <%
                // 查询订单明细
                String itemSql = "SELECT oi.*, u.shop_name FROM order_items oi " +
                                "LEFT JOIN users u ON oi.merchant_id = u.id " +
                                "WHERE oi.order_id = ?";
                PreparedStatement itemStmt = conn.prepareStatement(itemSql);
                itemStmt.setInt(1, orderId);
                itemRs = itemStmt.executeQuery();
                
                double itemTotal = 0;
                while (itemRs.next()) {
                    double subtotal = itemRs.getDouble("subtotal");
                    itemTotal += subtotal;
                    
                    // 商品状态
                    String itemStatus = itemRs.getString("item_status");
                    String itemStatusClass = "";
                    switch(itemStatus) {
                        case "待处理": itemStatusClass = "status-pending"; break;
                        case "已发货": itemStatusClass = "status-shipped"; break;
                        case "已完成": itemStatusClass = "status-completed"; break;
                    }
                %>
                <tr>
                    <td><%= itemRs.getString("product_name") %></td>
                    <td><%= itemRs.getString("shop_name") %></td>
                    <td>¥<%= itemRs.getDouble("price") %></td>
                    <td><%= itemRs.getInt("quantity") %></td>
                    <td>¥<%= subtotal %></td>
                    <td><span class="status <%= itemStatusClass %>"><%= itemStatus %></span></td>
                </tr>
                <%
                }
                itemRs.close();
                itemStmt.close();
                %>
            </tbody>
        </table>
        
        <div class="order-total">
            订单总金额：¥<%= totalAmount %>
        </div>
        
        <!-- 订单操作按钮 -->
        <div class="actions">
            <%
            if ("待支付".equals(status)) {
            %>
            <a href="pay_order.jsp?order_id=<%= orderId %>" class="btn btn-primary">立即支付</a>
            <a href="cancel_order.jsp?order_id=<%= orderId %>" class="btn btn-danger" onclick="return confirm('确定要取消订单吗？')">取消订单</a>
            <%
            } else if ("已发货".equals(status)) {
            %>
            <a href="confirm_receipt.jsp?order_id=<%= orderId %>" class="btn btn-primary" onclick="return confirm('确定已收到商品吗？')">确认收货</a>
            <%
            }
            %>
            <a href="order_detail.jsp?order_id=<%= orderId %>" class="btn btn-secondary">查看详情</a>
        </div>
    </div>
    
    <%
        } // end while
        
        if (orderCount == 0) {
    %>
    <div class="empty-state">
        <h3>暂无订单</h3>
        <p>您还没有下过订单，快去选购心仪的商品吧！</p>
        <a href="browse_products.jsp" class="btn btn-primary">去购物</a>
    </div>
    <%
        }
        
    } catch (Exception e) {
        e.printStackTrace();
    %>
    <div class="error" style="color: red; padding: 20px; text-align: center;">
        加载订单数据时出错：<%= e.getMessage() %>
    </div>
    <%
    } finally {
        try {
            if (itemRs != null) itemRs.close();
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (Exception e) {}
    }
    %>
    
    <!-- 移除原来页面底部的返回首页按钮 -->
</div>

<script>
// 页面加载完成后的一些初始化
window.onload = function() {
    console.log('我的订单页面加载完成');
};
</script>
</body>
</html>