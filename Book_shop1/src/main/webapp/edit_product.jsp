<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    <%@ page import="java.sql.*,com.data.ConnData" %>
<%
// 检查卖家身份
String userType = (String)session.getAttribute("user_type");
Integer userId = (Integer)session.getAttribute("user_id");

if (userId == null || !"seller".equals(userType)) {
    response.sendRedirect("login.jsp?error=请先登录卖家账号");
    return;
}

// 获取商品类型和ID
String productType = request.getParameter("type");
String productIdStr = request.getParameter("id");
if (productType == null || productIdStr == null) {
    response.sendRedirect("manage_products.jsp?error=无效的参数");
    return;
}

int productId = Integer.parseInt(productIdStr);

// 定义页面标题和表名
String pageTitle = "";
String tableName = "";
switch(productType) {
    case "books": pageTitle = "编辑图书"; tableName = "books"; break;
    case "electronics": pageTitle = "编辑数码产品"; tableName = "electronics"; break;
    case "food_drinks": pageTitle = "编辑食品饮料"; tableName = "food_drinks"; break;
    case "beauty_care": pageTitle = "编辑美妆个护"; tableName = "beauty_care"; break;
    case "sports_outdoor": pageTitle = "编辑运动户外"; tableName = "sports_outdoor"; break;
    default: response.sendRedirect("manage_products.jsp?error=不支持的商品类型"); return;
}

// 查询商品数据
Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

String sub_category = "", product_code = "", product_name = "", description = "", image = "";
double price = 0.0;
int stock = 0;
// 各品类特有字段
String author = "", publisher = "", isbn = ""; // 图书
String brand = "", model = "", color = "", warranty = ""; // 数码
String net_weight = "", shelf_life = "", storage_method = ""; // 食品
String type = "", volume = ""; // 美妆
String suitable_scene = ""; // 运动户外

try {
    ConnData objData = new ConnData();
    conn = objData.getConn();
    
    String sql = "SELECT * FROM " + tableName + " WHERE id = ? AND merchant_id = ?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setInt(1, productId);
    pstmt.setInt(2, userId);
    rs = pstmt.executeQuery();
    
    if (!rs.next()) {
        response.sendRedirect("manage_products.jsp?type=" + productType + "&error=商品不存在或无权编辑");
        return;
    }
    
    // 读取数据
    sub_category = rs.getString("sub_category") != null ? rs.getString("sub_category") : "";
    product_code = rs.getString("product_code") != null ? rs.getString("product_code") : "";
    if ("books".equals(productType)) {
        product_name = rs.getString("book_name") != null ? rs.getString("book_name") : "";
    } else {
        product_name = rs.getString("product_name") != null ? rs.getString("product_name") : "";
    }
    price = rs.getDouble("price");
    stock = rs.getInt("stock");
    description = rs.getString("description") != null ? rs.getString("description") : "";
    image = rs.getString("image") != null ? rs.getString("image") : "";
    
    // 各品类特有字段
    if ("books".equals(productType)) {
        author = rs.getString("author") != null ? rs.getString("author") : "";
        publisher = rs.getString("publisher") != null ? rs.getString("publisher") : "";
        isbn = rs.getString("isbn") != null ? rs.getString("isbn") : "";
    } else if ("electronics".equals(productType)) {
        brand = rs.getString("brand") != null ? rs.getString("brand") : "";
        model = rs.getString("model") != null ? rs.getString("model") : "";
        color = rs.getString("color") != null ? rs.getString("color") : "";
        warranty = rs.getString("warranty") != null ? rs.getString("warranty") : "";
    } else if ("food_drinks".equals(productType)) {
        net_weight = rs.getString("net_weight") != null ? rs.getString("net_weight") : "";
        shelf_life = rs.getString("shelf_life") != null ? rs.getString("shelf_life") : "";
        storage_method = rs.getString("storage_method") != null ? rs.getString("storage_method") : "";
    } else if ("beauty_care".equals(productType)) {
        type = rs.getString("type") != null ? rs.getString("type") : "";
        volume = rs.getString("volume") != null ? rs.getString("volume") : "";
        shelf_life = rs.getString("shelf_life") != null ? rs.getString("shelf_life") : "";
    } else if ("sports_outdoor".equals(productType)) {
        suitable_scene = rs.getString("suitable_scene") != null ? rs.getString("suitable_scene") : "";
        color = rs.getString("color") != null ? rs.getString("color") : "";
    }
} catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("manage_products.jsp?type=" + productType + "&error=加载失败");
    return;
} finally {
    try { if (rs != null) rs.close(); if (pstmt != null) pstmt.close(); if (conn != null) conn.close(); } catch (Exception e) {}
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= pageTitle %></title>
<style>
    body {font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5;}
    .container {max-width: 800px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);}
    h1 {color: #333; border-bottom: 2px solid #4CAF50; padding-bottom: 10px;}
    .form-group {margin: 15px 0;}
    label {display: inline-block; width: 120px; font-weight: bold; margin-bottom: 5px;}
    input[type="text"],input[type="number"],select,textarea {padding: 8px; width: 300px; border: 1px solid #ddd; border-radius: 4px; font-size: 14px;}
    input[type="file"] {padding: 5px;}
    .category-fields {background-color: #f9f9f9; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 4px solid #4CAF50;}
    .category-fields h3 {margin-top: 0; color: #4CAF50;}
    .btn-submit {background-color: #4CAF50; color: white; padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px;}
    .btn-submit:hover {background-color: #45a049;}
    .btn-cancel {background-color: #f44336; color: white; padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; margin-left: 10px;}
    .error-message {background-color: #ffebee; color: #c62828; padding: 10px; border-radius: 4px; margin-bottom: 15px; border-left: 4px solid #c62828;}
    .success-message {background-color: #e8f5e9; color: #2e7d32; padding: 10px; border-radius: 4px; margin-bottom: 15px; border-left: 4px solid #2e7d32;}
    .image-preview {margin: 10px 0;}
    .image-preview img {max-width: 200px; max-height: 200px; border: 1px solid #ddd; padding: 5px; border-radius: 4px;}
    .cssbuttons-io-button {background: #F7CCC6; color: white;font-family: inherit;padding: 0.35em;
        padding-left: 1.2em;font-size: 15px;font-weight: 500;border-radius: 0.9em;border: none;
        letter-spacing: 0.05em;display: inline-flex;align-items: center;box-shadow: inset 0 0 1.6em -0.6em #DDEFBB;
        overflow: hidden;position: relative;height: 2.8em;padding-right: 3.3em;cursor: pointer;text-decoration: none; /* 清除a标签下划线 */margin-top: 30px;}
    .cssbuttons-io-button .icon {background: white;margin-left: 1em;position: absolute;display: flex;align-items: center;justify-content: center;height: 2.2em;width: 2.2em;
        border-radius: 0.7em;box-shadow: 0.1em 0.1em 0.6em 0.2em #DDEFBB;right: 0.3em;transition: all 0.3s;}
    .cssbuttons-io-button:hover .icon {width: calc(100% - 0.6em);}
    .cssbuttons-io-button .icon svg {width: 1.1em;transition: transform 0.3s;color: #2563eb;}
    .cssbuttons-io-button:hover .icon svg {transform: translateX(0.1em);}
    .cssbuttons-io-button:active .icon {transform: scale(0.95);}
    /* 响应式适配 */
    @media (max-width: 768px) {
        .container {padding: 20px;}
        .welcome-title {font-size: 24px;}
        .section-title {font-size: 18px;}
        .function-card {padding: 12px 16px;}
        .card-icon {width: 40px;height: 40px;font-size: 18px;}
        .card-text {font-size: 14px;}
    }
</style>
<script src="JS/jquery-3.7.1.js"></script>
<script>
$(document).ready(function() {
    // 显示对应分类的字段
    var productType = '<%= productType %>';
    $('#' + productType + '_fields').show();
    
    // 初始化二级分类
    var subSelect = $('#sub_category');
    subSelect.empty().append('<option value="">请选择</option>');
    var options = {
        'books': ['文学小说', '科技科普', '教辅考试', '杂志期刊', '儿童读物', '经济管理'],
        'electronics': ['手机通讯', '电脑办公', '摄影摄像', '智能设备', '影音娱乐', '家电'],
        'food_drinks': ['休闲零食', '酒水冲饮', '生鲜蔬果', '粮油调味', '滋补保健', '方便食品'],
        'beauty_care': ['护肤彩妆', '香水香氛', '个人护理', '美容工具', '男士护理', '防晒用品'],
        'sports_outdoor': ['运动服饰', '健身器材', '户外装备', '球类运动', '游泳潜水', '骑行运动']
    };
    if (options[productType]) {
        options[productType].forEach(function(item) {
            var selected = (item === '<%= sub_category %>') ? 'selected' : '';
            subSelect.append('<option value="' + item + '" ' + selected + '>' + item + '</option>');
        });
    }
});
</script>
</head>
<body>
<div class="container">
    <h1><%= pageTitle %></h1>
    <p><strong>卖家：</strong><%= session.getAttribute("username") %> | <strong>商品ID：</strong><%= productId %></p>
    
    <form action="UpdateProductServlet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="product_type" value="<%= productType %>">
        <input type="hidden" name="product_id" value="<%= productId %>">
        
        <div class="form-group">
            <label>商品分类：</label>
            <input type="text" value="<%= 
                productType.equals("books") ? "图书音像" : 
                productType.equals("electronics") ? "数码电子" : 
                productType.equals("food_drinks") ? "食品饮料" : 
                productType.equals("beauty_care") ? "美妆个护" : "运动户外" 
            %>" readonly style="background-color:#f5f5f5;">
        </div>
        
        <div class="form-group">
            <label>二级分类：</label>
            <select id="sub_category" name="sub_category" required>
                <!-- 由JS动态生成 -->
            </select>
        </div>
        
        <div class="form-group">
            <label>商品编码：</label>
            <input type="text" name="product_code" value="<%= product_code %>" required>
        </div>
        
        <div class="form-group">
            <label>商品名称：</label>
            <input type="text" name="product_name" value="<%= product_name %>" required>
        </div>
        
        <div class="form-group">
            <label>价格：</label>
            <input type="number" name="price" step="0.01" min="0" value="<%= price %>" required> 元
        </div>
        
        <div class="form-group">
            <label>库存：</label>
            <input type="number" name="stock" min="0" value="<%= stock %>" required>
        </div>
        
        <div class="form-group">
            <label>商品图片：</label><br>
            <% if (image != null && !image.isEmpty()) { %>
                <div class="image-preview">
                    <p>当前图片：</p>
                    <img src="<%= image %>" alt="商品图片" onerror="this.style.display='none'">
                </div>
            <% } %>
            <input type="file" name="product_image" accept="image/*">
            <small style="color: #666;">不选择新图片则保留原图</small>
        </div>
        
        <div class="form-group">
            <label>商品描述：</label><br>
            <textarea name="description" rows="4" cols="60"><%= description %></textarea>
        </div>
        
        <!-- 图书特定字段 -->
        <div id="books_fields" class="category-fields" style="display:none;">
            <h3>图书信息</h3>
            <div class="form-group"><label>作者：</label><input type="text" name="author" value="<%= author %>"></div>
            <div class="form-group"><label>出版社：</label><input type="text" name="publisher" value="<%= publisher %>"></div>
            <div class="form-group"><label>ISBN：</label><input type="text" name="isbn" value="<%= isbn %>"></div>
        </div>
        
        <!-- 数码电子特定字段 -->
        <div id="electronics_fields" class="category-fields" style="display:none;">
            <h3>数码信息</h3>
            <div class="form-group"><label>品牌：</label><input type="text" name="brand" value="<%= brand %>"></div>
            <div class="form-group"><label>型号：</label><input type="text" name="model" value="<%= model %>"></div>
            <div class="form-group"><label>颜色：</label><input type="text" name="color" value="<%= color %>"></div>
            <div class="form-group"><label>保修期：</label><input type="text" name="warranty" value="<%= warranty %>"></div>
        </div>
        
        <!-- 食品饮料特定字段 -->
        <div id="food_drinks_fields" class="category-fields" style="display:none;">
            <h3>食品信息</h3>
            <div class="form-group"><label>净含量：</label><input type="text" name="net_weight" value="<%= net_weight %>"></div>
            <div class="form-group"><label>保质期：</label><input type="text" name="shelf_life" value="<%= shelf_life %>"></div>
            <div class="form-group"><label>存储方式：</label><input type="text" name="storage_method" value="<%= storage_method %>"></div>
        </div>
        
        <!-- 美妆个护特定字段 -->
        <div id="beauty_care_fields" class="category-fields" style="display:none;">
            <h3>美妆信息</h3>
            <div class="form-group"><label>产品类型：</label><input type="text" name="type" value="<%= type %>"></div>
            <div class="form-group"><label>容量：</label><input type="text" name="volume" value="<%= volume %>"></div>
            <div class="form-group"><label>保质期：</label><input type="text" name="shelf_life" value="<%= shelf_life %>"></div>
        </div>
        
        <!-- 运动户外特定字段 -->
        <div id="sports_outdoor_fields" class="category-fields" style="display:none;">
            <h3>运动户外信息</h3>
            <div class="form-group"><label>适用场景：</label><input type="text" name="suitable_scene" value="<%= suitable_scene %>"></div>
            <div class="form-group"><label>颜色：</label><input type="text" name="color" value="<%= color %>"></div>
        </div>
        
        <div style="margin: 25px 0;">
            <button type="submit" class="btn-submit">保存修改</button>
            <button type="button" class="btn-cancel" onclick="history.back()">取消</button>
        </div>
    </form>
    
    
        <a href="manage_products.jsp" class="cssbuttons-io-button">
            返回商品列表
            <div class="icon">
                <svg
                    height="24"
                    width="24"
                    viewBox="0 0 24 24"
                    xmlns="http://www.w3.org/2000/svg"
                >
                    <path d="M0 0h24v24H0z" fill="none"></path>
                    <path
                        d="M16.172 11l-5.364-5.364 1.414-1.414L20 12l-7.778 7.778-1.414-1.414L16.172 13H4v-2z"
                        fill="currentColor"
                    ></path>
                </svg>
            </div>
        </a>
    
    
    <%-- <p><a href="manage_products.jsp?type=<%= productType %>">返回商品列表</a></p> --%>
</div>
</body>
</html>