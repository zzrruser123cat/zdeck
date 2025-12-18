<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单发货 - 卖家中心</title>
<style>
    .container { max-width: 600px; margin: 50px auto; padding: 20px; background: #fff; border-radius: 8px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    h1 { color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
    .info-item { margin: 15px 0; color: #666; }
    .info-item strong { color: #333; }
    .btn { padding: 10px 20px; background: #4CAF50; color: #fff; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; text-decoration: none; display: inline-block; }
    .msg-box { padding: 12px; border-radius: 4px; margin-bottom: 20px; text-align: center; }
    .msg-success { background: #d4edda; color: #155724; }
    .msg-error { background: #f8d7da; color: #721c24; }
</style>
</head>
<body>
<div class="container">
    <%
    // 检查卖家身份
    Integer userId = (Integer)session.getAttribute("user_id");
    String userType = (String)session.getAttribute("user_type");
    if (userId == null || !"seller".equals(userType)) {
        out.print("<div class='msg-error'>请以卖家身份登录</div>");
        return;
    }

    // 获取订单项ID
    String itemIdStr = request.getParameter("item_id");
    if (itemIdStr == null || itemIdStr.trim().isEmpty()) {
        out.print("<div class='msg-error'>订单项ID不能为空</div>");
        return;
    }
    int itemId = Integer.parseInt(itemIdStr);

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String msg = "";
    String msgType = "";
    // 订单项信息
    String productName = "";
    String itemStatus = "待处理";
    String orderNumber = "";

    try {
        ConnData objData = new ConnData();
        conn = objData.getConn();
        // 新增：开启事务，确保库存扣减和订单状态更新原子性
        conn.setAutoCommit(false);
        
        // 查询订单项+订单信息（无论是否操作，都查最新状态）
        String itemSql = "SELECT oi.product_name, oi.item_status, o.order_number, " +
                        "oi.product_type, oi.product_id, oi.quantity " + // 新增：获取库存扣减所需字段
                        "FROM order_items oi JOIN orders o ON oi.order_id = o.id " +
                        "WHERE oi.id = ? AND oi.merchant_id = ?";
        pstmt = conn.prepareStatement(itemSql);
        pstmt.setInt(1, itemId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();
        
        if (!rs.next()) {
            msg = "无权操作该订单项";
            msgType = "error";
        } else {
            productName = rs.getString("product_name");
            itemStatus = rs.getString("item_status");
            orderNumber = rs.getString("order_number");
            // 新增：获取库存扣减所需参数
            String productType = rs.getString("product_type");
            int productId = rs.getInt("product_id");
            int quantity = rs.getInt("quantity");
            rs.close();
            pstmt.close();

            // 处理发货操作
            if ("POST".equals(request.getMethod()) || "GET".equals(request.getMethod()) && request.getParameter("confirm") != null) {
                if (!"待处理".equals(itemStatus)) {
                    msg = "该订单已处理，无需重复操作";
                    msgType = "error";
                } else {
                    // ======================== 新增：库存校验（核心位置） ========================
                    String checkStockSql = "";
                    switch (productType) {
                        case "books": checkStockSql = "SELECT stock FROM books WHERE id = ? AND merchant_id = ?"; break;
                        case "electronics": checkStockSql = "SELECT stock FROM electronics WHERE id = ? AND merchant_id = ?"; break;
                        case "food_drinks": checkStockSql = "SELECT stock FROM food_drinks WHERE id = ? AND merchant_id = ?"; break;
                        case "beauty_care": checkStockSql = "SELECT stock FROM beauty_care WHERE id = ? AND merchant_id = ?"; break;
                        case "sports_outdoor": checkStockSql = "SELECT stock FROM sports_outdoor WHERE id = ? AND merchant_id = ?"; break;
                        default: throw new Exception("不支持的商品类型：" + productType);
                    }
                    PreparedStatement checkPstmt = conn.prepareStatement(checkStockSql);
                    checkPstmt.setInt(1, productId);
                    checkPstmt.setInt(2, userId);
                    ResultSet stockRs = checkPstmt.executeQuery();
                    int currentStock = 0;
                    if (stockRs.next()) {
                        currentStock = stockRs.getInt("stock");
                    } else {
                        stockRs.close();
                        checkPstmt.close();
                        throw new Exception("商品不存在，无法校验库存");
                    }
                    stockRs.close();
                    checkPstmt.close();
                    // 校验库存是否足够
                    if (currentStock < quantity) {
                        throw new Exception("库存不足，当前库存：" + currentStock + "，需扣减：" + quantity);
                    }
                    // ======================== 库存校验结束 ========================

                    // 新增：扣减对应商品的库存
                    String updateStockSql = "";
                    switch (productType) {
                        case "books":
                            updateStockSql = "UPDATE books SET stock = stock - ? WHERE id = ? AND merchant_id = ?";
                            break;
                        case "electronics":
                            updateStockSql = "UPDATE electronics SET stock = stock - ? WHERE id = ? AND merchant_id = ?";
                            break;
                        case "food_drinks":
                            updateStockSql = "UPDATE food_drinks SET stock = stock - ? WHERE id = ? AND merchant_id = ?";
                            break;
                        case "beauty_care":
                            updateStockSql = "UPDATE beauty_care SET stock = stock - ? WHERE id = ? AND merchant_id = ?";
                            break;
                        case "sports_outdoor":
                            updateStockSql = "UPDATE sports_outdoor SET stock = stock - ? WHERE id = ? AND merchant_id = ?";
                            break;
                        default:
                            throw new Exception("不支持的商品类型：" + productType);
                    }
                    // 执行库存扣减
                    PreparedStatement stockPstmt = conn.prepareStatement(updateStockSql);
                    stockPstmt.setInt(1, quantity);
                    stockPstmt.setInt(2, productId);
                    stockPstmt.setInt(3, userId);
                    int stockAffected = stockPstmt.executeUpdate();
                    stockPstmt.close();
                    if (stockAffected == 0) {
                        throw new Exception("库存扣减失败（商品不存在或库存不足）");
                    }

                    // 原有逻辑：更新订单项状态为“已发货”
                    String updateItemSql = "UPDATE order_items SET item_status = '已发货' WHERE id = ?";
                    pstmt = conn.prepareStatement(updateItemSql);
                    pstmt.setInt(1, itemId);
                    int affectedRows = pstmt.executeUpdate();
                    pstmt.close();
                    
                    if (affectedRows == 0) {
                        throw new Exception("发货操作失败");
                    }

                    // 原有逻辑：检查该订单下所有订单项是否都已发货
                    String checkAllShippedSql = "SELECT COUNT(*) as unshipped FROM order_items " +
                                               "WHERE order_id = (SELECT order_id FROM order_items WHERE id = ?) " +
                                               "AND item_status != '已发货'";
                    pstmt = conn.prepareStatement(checkAllShippedSql);
                    pstmt.setInt(1, itemId);
                    rs = pstmt.executeQuery();
                    if (rs.next() && rs.getInt("unshipped") == 0) {
                        String updateOrderSql = "UPDATE orders SET status = '已发货' WHERE id = (SELECT order_id FROM order_items WHERE id = ?)";
                        pstmt = conn.prepareStatement(updateOrderSql);
                        pstmt.setInt(1, itemId);
                        pstmt.executeUpdate();
                    }
                    rs.close();
                    pstmt.close();

                    // 重新查询最新状态
                    pstmt = conn.prepareStatement(itemSql);
                    pstmt.setInt(1, itemId);
                    pstmt.setInt(2, userId);
                    rs = pstmt.executeQuery();
                    if (rs.next()) {
                        itemStatus = rs.getString("item_status");
                    }
                    // 新增：提交事务
                    conn.commit();
                    msg = "已成功标记为发货，库存已扣减！"; // 调整提示语
                    msgType = "success";
                }
            }
        }

    } catch (Exception e) {
        // 新增：事务回滚
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
        e.printStackTrace();
        msg = "发货失败：" + e.getMessage();
        msgType = "error";
    } finally {
        // 新增：恢复自动提交并关闭连接
        try {
            if (conn != null) {
                conn.setAutoCommit(true);
            }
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

    <h1>订单发货操作</h1>
    <div class="info-item">订单号：<strong><%= orderNumber %></strong></div>
    <div class="info-item">商品名称：<strong><%= productName %></strong></div>
    <div class="info-item">当前状态：<span style="color: #4CAF50; font-weight: bold;"><%= itemStatus %></span></div>

    <% if ("待处理".equals(itemStatus)) { %>
        <form method="post" style="margin-top: 20px;">
            <button type="submit" class="btn" onclick="return confirm('确定要标记为发货吗？')">确认发货</button>
        </form>
    <% } else { %>
        <div style="margin-top: 20px;">
            <a href="seller_orders.jsp" class="btn">返回卖家订单列表</a>
        </div>
    <% } %>
</div>
</body>
</html>