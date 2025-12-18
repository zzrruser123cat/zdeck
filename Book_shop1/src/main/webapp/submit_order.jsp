<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*,java.util.Map.Entry" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.object.Product,com.object.ShoppingCart" %>
<%@ page import="com.data.ConnData" %>
<%
// 检查用户是否登录
Integer userId = (Integer)session.getAttribute("user_id");
if (userId == null) {
    response.sendRedirect("login.jsp?error=请先登录");
    return;
}

// 获取购物车
ShoppingCart cart = (ShoppingCart)session.getAttribute("shopping_cart");
if (cart == null || cart.isEmpty()) {
    response.sendRedirect("view_cart.jsp?error=购物车为空");
    return;
}

HashMap<Product, Integer> cartItems = cart.getCartItems();
double totalAmount = cart.getTotalAmount();

// 处理表单提交
if ("POST".equals(request.getMethod())) {
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    PreparedStatement merchantStmt = null;
    ResultSet merchantRs = null;
    
    try {
        ConnData objData = new ConnData();
        conn = objData.getConn();
        
        // 获取配送信息
        String receiverName = request.getParameter("receiver_name");
        String receiverPhone = request.getParameter("receiver_phone");
        String receiverAddress = request.getParameter("receiver_address");
        String paymentMethod = request.getParameter("payment_method");
        String orderNote = request.getParameter("order_note");
        
        if ("alipay".equals(paymentMethod)) {
            paymentMethod = "支付宝";
        } else if ("wechat".equals(paymentMethod)) {
            paymentMethod = "微信支付";
        } else if ("bank".equals(paymentMethod)) {
            paymentMethod = "银行转账";
        } else if ("cash".equals(paymentMethod)) {
            paymentMethod = "货到付款";
        }
        
        if (receiverName == null || receiverName.trim().isEmpty() ||
            receiverPhone == null || receiverPhone.trim().isEmpty() ||
            receiverAddress == null || receiverAddress.trim().isEmpty()) {
            throw new Exception("请填写完整的配送信息");
        }
        
        // 开始事务
        conn.setAutoCommit(false);
        
        // 1. 创建主订单（orders的created_at自动填充）
        String orderSql = "INSERT INTO orders (buyer_id, total_amount, receiver_name, receiver_phone, " +
                         "receiver_address, payment_method, order_note, status) " +
                         "VALUES (?, ?, ?, ?, ?, ?, ?, '待支付')";
        pstmt = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS);
        pstmt.setInt(1, userId);
        // 修复：用BigDecimal匹配数据库DECIMAL类型，避免精度丢失
        pstmt.setBigDecimal(2, new java.math.BigDecimal(String.valueOf(totalAmount)));
        pstmt.setString(3, receiverName.trim());
        pstmt.setString(4, receiverPhone.trim());
        pstmt.setString(5, receiverAddress.trim());
        pstmt.setString(6, paymentMethod);
        pstmt.setString(7, orderNote != null ? orderNote.trim() : "");
        pstmt.executeUpdate();
        
        // 获取生成的订单ID
        rs = pstmt.getGeneratedKeys();
        int orderId = 0;
        if (rs.next()) {
            orderId = rs.getInt(1);
        }
        rs.close();
        pstmt.close();
        
        if (orderId == 0) {
            throw new Exception("创建订单失败");
        }
        
        // 2. 创建订单明细（created_at自动填充，无需手动传值）
        String orderItemSql = "INSERT INTO order_items (order_id, merchant_id, product_type, product_id, " +
                             "product_name, price, quantity, subtotal) " +
                             "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        pstmt = conn.prepareStatement(orderItemSql);
        
        Iterator<Entry<Product, Integer>> iterator = cartItems.entrySet().iterator();
        while (iterator.hasNext()) {
            Entry<Product, Integer> entry = iterator.next();
            Product product = entry.getKey();
            int quantity = entry.getValue();
            double subtotal = product.getPrice() * quantity;
            
            // 查询商品的卖家ID
            String merchantSql = "SELECT merchant_id FROM " + product.getCategory() + " WHERE id = ?";
            merchantStmt = conn.prepareStatement(merchantSql);
            merchantStmt.setInt(1, product.getId());
            merchantRs = merchantStmt.executeQuery();
            
            int merchantId = 0;
            if (merchantRs.next()) {
                merchantId = merchantRs.getInt("merchant_id");
            } else {
                throw new Exception("未找到商品ID为 " + product.getId() + " 的卖家信息");
            }
            merchantRs.close();
            merchantStmt.close();
            
            // 插入订单明细（修复数据类型，避免报错）
            pstmt.setInt(1, orderId);
            pstmt.setInt(2, merchantId);  // 卖家ID
            pstmt.setString(3, product.getCategory());
            pstmt.setInt(4, product.getId());
            pstmt.setString(5, product.getProductName());
            pstmt.setBigDecimal(6, new java.math.BigDecimal(String.valueOf(product.getPrice())));
            pstmt.setInt(7, quantity);
            pstmt.setBigDecimal(8, new java.math.BigDecimal(String.valueOf(subtotal)));
            pstmt.addBatch();
        }
        
        pstmt.executeBatch();
        pstmt.close();
        
        // 3. 更新商品库存（可选，保留注释）
       /* for (Entry<Product, Integer> entry : cartItems.entrySet()) {
            Product product = entry.getKey();
            int quantity = entry.getValue();
            
            String updateSql = "";
            switch(product.getCategory()) {
                case "books":
                    updateSql = "UPDATE books SET stock = stock - ? WHERE id = ?";
                    break;
                case "electronics":
                    updateSql = "UPDATE electronics SET stock = stock - ? WHERE id = ?";
                    break;
                case "food_drinks":
                    updateSql = "UPDATE food_drinks SET stock = stock - ? WHERE id = ?";
                    break;
                case "beauty_care":
                    updateSql = "UPDATE beauty_care SET stock = stock - ? WHERE id = ?";
                    break;
                case "sports_outdoor":
                    updateSql = "UPDATE sports_outdoor SET stock = stock - ? WHERE id = ?";
                    break;
                default:
                    System.out.println("未知商品类型: " + product.getCategory());
                    continue;
            }
            
            if (!updateSql.isEmpty()) {
                pstmt = conn.prepareStatement(updateSql);
                pstmt.setInt(1, quantity);
                pstmt.setInt(2, product.getId());
                int updated = pstmt.executeUpdate();
                System.out.println("更新库存: " + updated + " 行, 商品ID: " + product.getId());
                pstmt.close();
            }
        }*/
        
        // 提交事务
        conn.commit();
        
        // 清空购物车
        session.removeAttribute("shopping_cart");
        
        // 跳转到订单成功页面
        response.sendRedirect("order_success.jsp?order_id=" + orderId);
        return;
        
    } catch (Exception e) {
        // 回滚事务
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
        e.printStackTrace();
        out.print("<div style='color:red; background-color:#ffeeee; padding:10px; border:1px solid red; border-radius:5px; margin-bottom:20px;'>");
        out.print("<strong>订单提交失败：</strong>" + e.getMessage() + "<br>");
        out.print("错误详情：" + e.getClass().getName());
        out.print("</div>");
    } finally {
        try {
            if (merchantRs != null) merchantRs.close();
            if (merchantStmt != null) merchantStmt.close();
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>提交订单</title>
<style>
    /* 样式保持不变 */
    body { font-family: Arial, sans-serif; margin: 20px; }
    .container { max-width: 800px; margin: 0 auto; }
    .section { margin-bottom: 30px; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }
    .section h3 { margin-top: 0; color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px; }
    table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
    th, td { padding: 10px; text-align: left; border: 1px solid #ddd; }
    th { background-color: #f2f2f2; }
    .total-row { font-weight: bold; background-color: #f9f9f9; }
    .form-group { margin-bottom: 15px; }
    .form-group label { display: block; margin-bottom: 5px; font-weight: bold; }
    .form-group input, .form-group select, .form-group textarea {
        width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px;
    }
    .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
        outline: none; border-color: #4CAF50;
    }
    .btn { 
        background-color: #4CAF50; color: white; padding: 12px 24px;
        border: none; border-radius: 4px; cursor: pointer; font-size: 16px;
    }
    .btn:hover { background-color: #45a049; }
    .error { color: red; margin-bottom: 15px; }
    
</style>
</head>
<body>
<div class="container">
    <h1>提交订单</h1>
    
    <% String error = request.getParameter("error");
       if (error != null) { %>
        <div class="error"><%= error %></div>
    <% } %>
    
    <!-- 订单概览 -->
    <div class="section">
        <h3>订单概览</h3>
        <table>
            <tr>
                <th>商品名称</th>
                <th>单价</th>
                <th>数量</th>
                <th>小计</th>
                <th>卖家</th>
            </tr>
            <%
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                ConnData objData = new ConnData();
                conn = objData.getConn();
                
                Iterator<Entry<Product, Integer>> iterator = cartItems.entrySet().iterator();
                while (iterator.hasNext()) {
                    Entry<Product, Integer> entry = iterator.next();
                    Product product = entry.getKey();
                    int quantity = entry.getValue();
                    double subtotal = product.getPrice() * quantity;
                    
                    // 查询卖家信息
                    String merchantSql = "SELECT u.shop_name FROM " + product.getCategory() + " p " +
                                        "JOIN users u ON p.merchant_id = u.id " +
                                        "WHERE p.id = ?";
                    pstmt = conn.prepareStatement(merchantSql);
                    pstmt.setInt(1, product.getId());
                    rs = pstmt.executeQuery();
                    
                    String shopName = "未知店铺";
                    if (rs.next()) {
                        shopName = rs.getString("shop_name");
                    }
                    rs.close();
                    pstmt.close();
            %>
            <tr>
                <td><%= product.getProductName() %></td>
                <td><%= product.getPrice() %>元</td>
                <td><%= quantity %></td>
                <td><%= subtotal %>元</td>
                <td><%= shopName %></td>
            </tr>
            <%
                }
            } catch (Exception e) {
                e.printStackTrace();
            } finally {
                try {
                    if (rs != null) rs.close();
                    if (pstmt != null) pstmt.close();
                    if (conn != null) conn.close();
                } catch (Exception e) {}
            }
            %>
            <tr class="total-row">
                <td colspan="4" align="right">订单总金额：</td>
                <td><strong><%= totalAmount %>元</strong></td>
            </tr>
        </table>
        <p>共 <%= cartItems.size() %> 件商品</p>
    </div>
    
    <!-- 配送信息表单（保持不变） -->
    <div class="section">
        <h3>配送信息</h3>
        <form action="submit_order.jsp" method="post" onsubmit="return validateForm()">
            <div class="form-group">
                <label for="receiver_name">收货人姓名：</label>
                <input type="text" id="receiver_name" name="receiver_name" required 
                       value="<%= session.getAttribute("username") %>">
            </div>
            
            <div class="form-group">
                <label for="receiver_phone">收货人电话：</label>
                <input type="tel" id="receiver_phone" name="receiver_phone" required 
                       pattern="[0-9]{11}" placeholder="11位手机号码">
            </div>
            
            <div class="form-group">
                <label for="receiver_address">收货地址：</label>
                <textarea id="receiver_address" name="receiver_address" rows="3" required 
                          placeholder="请填写详细的收货地址"></textarea>
            </div>
            
            <div class="form-group">
                <label for="payment_method">支付方式：</label>
                <select id="payment_method" name="payment_method" required>
                    <option value="alipay">支付宝</option>
                    <option value="wechat">微信支付</option>
                    <option value="bank">银行转账</option>
                    <option value="cash">货到付款</option>
                </select>
            </div>
            
            <div class="form-group">
                <label for="order_note">订单备注：</label>
                <textarea id="order_note" name="order_note" rows="3" 
                          placeholder="可填写特殊要求（如配送时间、包装要求等）"></textarea>
            </div>
            
            <div class="form-group">
                <input type="submit" class="btn" value="提交订单">
                <a href="view_cart.jsp" style="margin-left: 20px;">返回修改购物车</a>
            </div> 
            
    
    <!-- 温馨提示 -->
    <div class="section" style="background-color: #f9f9f9;">
        <h3>温馨提示</h3>
        <ul>
            <li>请仔细核对收货信息，确保准确无误</li>
            <li>提交订单后，您可以在"我的订单"中查看订单状态</li>
            <li>如有问题，请联系客服热线：400-123-4567</li>
            <li>正常配送时间为1-3个工作日</li>
        </ul>
    </div>
</div>

<script>
function validateForm() {
    var phone = document.getElementById('receiver_phone').value;
    var address = document.getElementById('receiver_address').value.trim();
    
    // 验证手机号
    var phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(phone)) {
        alert('请输入正确的11位手机号码');
        return false;
    }
    
    // 验证地址长度
    if (address.length < 5) {
        alert('请填写完整的收货地址，至少5个字符');
        return false;
    }
    
    // 确认提交
    return confirm('确定要提交订单吗？订单总金额：<%= totalAmount %>元');
}
</script>
</body>
</html>