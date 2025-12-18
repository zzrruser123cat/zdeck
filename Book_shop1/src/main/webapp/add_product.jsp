<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
String userType = (String)session.getAttribute("user_type");
Integer userId = (Integer)session.getAttribute("user_id");

if (userId == null || !"seller".equals(userType)) {
    response.sendRedirect("login.jsp?error=请先登录卖家账号");
    return;
}

String error = request.getParameter("error");
String success = request.getParameter("success");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>发布商品</title>
<style>
    /* 添加样式美化页面 */
    body {
        font-family: Arial, sans-serif;
        margin: 20px;
        background-color: #f5f5f5;
    }
    .container {
        max-width: 800px;
        margin: 0 auto;
        background: white;
        padding: 20px;
        border-radius: 8px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
    }
    h1 {
        color: #333;
        border-bottom: 2px solid #4CAF50;
        padding-bottom: 10px;
    }
    .form-group {
        margin: 15px 0;
    }
    label {
        display: inline-block;
        width: 120px;
        font-weight: bold;
        margin-bottom: 5px;
    }
    input[type="text"],
    input[type="number"],
    input[type="file"],
    select,
    textarea {
        padding: 8px;
        width: 300px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 14px;
    }
    input[type="file"] {
        padding: 5px;
    }
    .category-fields {
        background-color: #f9f9f9;
        padding: 15px;
        margin: 15px 0;
        border-radius: 5px;
        border-left: 4px solid #4CAF50;
    }
    .category-fields h3 {
        margin-top: 0;
        color: #4CAF50;
    }
    .btn-submit {
        background-color: #4CAF50;
        color: white;
        padding: 10px 20px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-size: 16px;
    }
    .btn-submit:hover {
        background-color: #45a049;
    }
    .btn-cancel {
        background-color: #f44336;
        color: white;
        padding: 10px 20px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-size: 16px;
        margin-left: 10px;
    }
    .error-message {
        background-color: #ffebee;
        color: #c62828;
        padding: 10px;
        border-radius: 4px;
        margin-bottom: 15px;
        border-left: 4px solid #c62828;
    }
    .success-message {
        background-color: #e8f5e9;
        color: #2e7d32;
        padding: 10px;
        border-radius: 4px;
        margin-bottom: 15px;
        border-left: 4px solid #2e7d32;
    }
    
    
    
    
    
    
    .cssbuttons-io-button {
        background: #F7CCC6; 
        color: white;
        font-family: inherit;
        padding: 0.35em;
        padding-left: 1.2em;
        font-size: 15px;
        font-weight: 500;
        border-radius: 0.9em;
        border: none;
        letter-spacing: 0.05em;
        display: inline-flex;
        align-items: center;
        box-shadow: inset 0 0 1.6em -0.6em #DDEFBB;
        overflow: hidden;
        position: relative;
        height: 2.8em;
        padding-right: 3.3em;
        cursor: pointer;
        text-decoration: none; /* 清除a标签下划线 */
        margin-top: 30px;
    }
    .cssbuttons-io-button .icon {
        background: white;
        margin-left: 1em;
        position: absolute;
        display: flex;
        align-items: center;
        justify-content: center;
        height: 2.2em;
        width: 2.2em;
        border-radius: 0.7em;
        box-shadow: 0.1em 0.1em 0.6em 0.2em #DDEFBB;
        right: 0.3em;
        transition: all 0.3s;
    }
    .cssbuttons-io-button:hover .icon {
        width: calc(100% - 0.6em);
    }
    .cssbuttons-io-button .icon svg {
        width: 1.1em;
        transition: transform 0.3s;
        color: #2563eb;
    }
    .cssbuttons-io-button:hover .icon svg {
        transform: translateX(0.1em);
    }
    .cssbuttons-io-button:active .icon {
        transform: scale(0.95);
    }
    /* 响应式适配 */
    @media (max-width: 768px) {
        .container {
            padding: 20px;
        }
        .welcome-title {
            font-size: 24px;
        }
        .section-title {
            font-size: 18px;
        }
        .function-card {
            padding: 12px 16px;
        }
        .card-icon {
            width: 40px;
            height: 40px;
            font-size: 18px;
        }
        .card-text {
            font-size: 14px;
        }
    }
    
    
    
    
    
    
    
</style>
<script src="JS/jquery-3.7.1.js"></script>
<script>
$(document).ready(function() {
    // 分类切换
    $('#category').change(function() {
        var category = $(this).val();
        // 隐藏所有分类字段
        $('.category-fields').hide();
        // 显示选中的分类字段
        if (category) {
            $('#' + category + '_fields').show();
        }
        
        // 更新二级分类选项
        updateSubCategories(category);
    });
    
    function updateSubCategories(category) {
        var subSelect = $('#sub_category');
        subSelect.empty();
        subSelect.append('<option value="">请选择</option>');
        
        var options = {
            'books': ['文学小说', '科技科普', '教辅考试', '杂志期刊', '儿童读物', '经济管理'],
            'electronics': ['手机通讯', '电脑办公', '摄影摄像', '智能设备', '影音娱乐', '家电'],
            'food_drinks': ['休闲零食', '酒水冲饮', '生鲜蔬果', '粮油调味', '滋补保健', '方便食品'],
            'beauty_care': ['护肤彩妆', '香水香氛', '个人护理', '美容工具', '男士护理', '防晒用品'],
            'sports_outdoor': ['运动服饰', '健身器材', '户外装备', '球类运动', '游泳潜水', '骑行运动']
        };
        
        if (options[category]) {
            options[category].forEach(function(item) {
                subSelect.append('<option value="' + item + '">' + item + '</option>');
            });
        }
    }
    
    // 初始化显示第一个分类的字段
    $('#category').trigger('change');
});
</script>
</head>
<body>
<div class="container">
    <h1>发布商品</h1>
    <p><strong>卖家：</strong><%= session.getAttribute("username") %></p>
    
    <% if (error != null) { %>
        <div class="error-message"><%= error %></div>
    <% } %>
    
    <% if (success != null) { %>
        <div class="success-message"><%= success %></div>
    <% } %>
    
    <!-- 注意：enctype="multipart/form-data" 必须添加才能上传文件 -->
    <form action="AddProductServlet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="merchant_id" value="<%= userId %>">
        
        <div class="form-group">
            <label>商品分类：</label>
            <select id="category" name="category" required>
                <option value="">--请选择--</option>
                <option value="books">图书音像</option>
                <option value="electronics">数码电子</option>
                <option value="food_drinks">食品饮料</option>
                <option value="beauty_care">美妆个护</option>
                <option value="sports_outdoor">运动户外</option>
            </select>
        </div>
        
        <div class="form-group">
            <label>二级分类：</label>
            <select id="sub_category" name="sub_category" required>
                <option value="">--请先选择大类--</option>
            </select>
        </div>
        
        <div class="form-group">
            <label>商品编码：</label>
            <input type="text" name="product_code" required>
            <small style="color: #666; margin-left: 10px;">建议格式：B0001、EL001、FD001等</small>
        </div>
        
        <div class="form-group">
            <label>商品名称：</label>
            <input type="text" name="product_name" required>
        </div>
        
        <div class="form-group">
            <label>价格：</label>
            <input type="number" name="price" step="0.01" min="0" required> 元
        </div>
        
        <div class="form-group">
            <label>库存：</label>
            <input type="number" name="stock" min="0" required>
        </div>
        
        <div class="form-group">
            <label>商品图片：</label>
            <input type="file" name="product_image" accept="image/*">
            <small style="color: #666; margin-left: 10px;">支持JPG、PNG格式，建议大小不超过5MB</small>
        </div>
        
        <div class="form-group">
            <label>商品描述：</label><br>
            <textarea name="description" rows="4" cols="60" placeholder="请输入商品详细描述..."></textarea>
        </div>
        
        <!-- 图书特定字段 -->
        <div id="books_fields" class="category-fields" style="display:none;">
            <h3>图书信息</h3>
            <div class="form-group">
                <label>作者：</label>
                <input type="text" name="author">
            </div>
            <div class="form-group">
                <label>出版社：</label>
                <input type="text" name="publisher">
            </div>
            <div class="form-group">
                <label>ISBN：</label>
                <input type="text" name="isbn">
            </div>
        </div>
        
        <!-- 数码电子特定字段 -->
        <div id="electronics_fields" class="category-fields" style="display:none;">
            <h3>数码信息</h3>
            <div class="form-group">
                <label>品牌：</label>
                <input type="text" name="brand">
            </div>
            <div class="form-group">
                <label>型号：</label>
                <input type="text" name="model">
            </div>
            <div class="form-group">
                <label>颜色：</label>
                <input type="text" name="color">
            </div>
            <div class="form-group">
                <label>保修期：</label>
                <input type="text" name="warranty" placeholder="如：1年保修">
            </div>
        </div>
        
        <!-- 食品饮料特定字段 -->
        <div id="food_drinks_fields" class="category-fields" style="display:none;">
            <h3>食品信息</h3>
            <div class="form-group">
                <label>净含量：</label>
                <input type="text" name="net_weight" placeholder="如：500g">
            </div>
            <div class="form-group">
                <label>保质期：</label>
                <input type="text" name="shelf_life" placeholder="如：12个月">
            </div>
            <div class="form-group">
                <label>存储方式：</label>
                <input type="text" name="storage_method" placeholder="如：阴凉干燥处">
            </div>
        </div>
        
        <!-- 美妆个护特定字段 -->
        <div id="beauty_care_fields" class="category-fields" style="display:none;">
            <h3>美妆信息</h3>
            <div class="form-group">
                <label>产品类型：</label>
                <input type="text" name="type" placeholder="如：精华液、面霜等">
            </div>
            <div class="form-group">
                <label>容量：</label>
                <input type="text" name="volume" placeholder="如：30ml">
            </div>
            <div class="form-group">
                <label>保质期：</label>
                <input type="text" name="shelf_life" placeholder="如：3年">
            </div>
        </div>
        
        <!-- 运动户外特定字段 -->
        <div id="sports_outdoor_fields" class="category-fields" style="display:none;">
            <h3>运动户外信息</h3>
            <div class="form-group">
                <label>适用场景：</label>
                <input type="text" name="suitable_scene" placeholder="如：跑步健身、露营等">
            </div>
            <div class="form-group">
                <label>颜色：</label>
                <input type="text" name="color" placeholder="如：黑色、蓝色等">
            </div>
        </div>
        
        <div style="margin: 25px 0;">
            <button type="submit" class="btn-submit">发布商品</button>
            <button type="button" class="btn-cancel" onclick="history.back()">取消</button>
        </div>
    </form>
    
<!--     <p><a href="seller_dashboard.jsp">返回卖家中心</a></p> -->
    
    <a href="seller_dashboard.jsp" class="cssbuttons-io-button">
            返回卖家中心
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
    
    
</div>
</body>
</html>