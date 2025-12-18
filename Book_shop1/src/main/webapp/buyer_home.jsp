<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,com.data.ConnData" %>
<%
Integer userId = (Integer)session.getAttribute("user_id");
if (userId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// 查询热卖商品数据
java.util.List<java.util.Map<String, Object>> hotProducts = new java.util.ArrayList<>();
ConnData objData = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    objData = new ConnData();
    objData.getConn();
    
    // 查询热卖商品（下单次数最多的前5个商品）
    String sql = "SELECT " +
                 "    oi.product_type, " +
                 "    oi.product_id, " +
                 "    oi.product_name, " +
                 "    SUM(oi.quantity) as total_sold, " +
                 "    oi.price, " +
                 "    (SELECT image FROM books WHERE id = oi.product_id LIMIT 1) as book_image, " +
                 "    (SELECT image FROM electronics WHERE id = oi.product_id LIMIT 1) as elec_image, " +
                 "    (SELECT image FROM food_drinks WHERE id = oi.product_id LIMIT 1) as food_image, " +
                 "    (SELECT image FROM beauty_care WHERE id = oi.product_id LIMIT 1) as beauty_image, " +
                 "    (SELECT image FROM sports_outdoor WHERE id = oi.product_id LIMIT 1) as sport_image " +
                 "FROM order_items oi " +
                 "JOIN orders o ON oi.order_id = o.id " +
                 "WHERE o.status IN ('已支付', '已发货', '已完成','待处理') " +
                 "GROUP BY oi.product_type, oi.product_id, oi.product_name, oi.price " +
                 "ORDER BY total_sold DESC " +
                 "LIMIT 5";
    
    pstmt = objData.getPsmt(sql);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        java.util.Map<String, Object> product = new java.util.HashMap<>();
        product.put("product_type", rs.getString("product_type"));
        product.put("product_id", rs.getInt("product_id"));
        product.put("product_name", rs.getString("product_name"));
        product.put("total_sold", rs.getInt("total_sold"));
        product.put("price", rs.getDouble("price"));
        
        // 获取对应的图片
        String image = null;
        String type = rs.getString("product_type");
        switch(type) {
            case "books":
                image = rs.getString("book_image");
                break;
            case "electronics":
                image = rs.getString("elec_image");
                break;
            case "food_drinks":
                image = rs.getString("food_image");
                break;
            case "beauty_care":
                image = rs.getString("beauty_image");
                break;
            case "sports_outdoor":
                image = rs.getString("sport_image");
                break;
        }
        
        if (image == null || image.trim().isEmpty()) {
            image = "IMG/default_product.jpg";
        }
        product.put("image", image);
        
        hotProducts.add(product);
    }
    
} catch (Exception e) {
    e.printStackTrace();
} finally {
    try {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (objData != null) objData.close();
    } catch (Exception e) {}
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>买家首页</title>
    <style>
        /* 全局重置+基础样式 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Inter", "微软雅黑", sans-serif;
        }
        body {
            background: #f8f9fa;
            padding: 24px;
            min-height: 100vh;
        }
        /* 容器：极简留白+轻阴影 */
        .container {
            max-width: 1800px;
            margin: 0 auto;
            background: #ffffff;
            padding: 20px 36px;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
        }

        /* 顶部账户栏（购物车+我的订单+热卖榜单+退出登录） */
        .top-account {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
        }
        /* 新按钮样式（适配整体颜色） */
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
            display: flex;
            align-items: center;
            box-shadow: inset 0 0 1.6em -0.6em #DDEFBB;
            overflow: hidden;
            position: relative;
            height: 2.8em;
            padding-right: 3.3em;
            cursor: pointer;
            text-decoration: none;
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
        
        /* 热卖榜单按钮（特殊样式） */
        .hot-sale-btn {
            background: linear-gradient(135deg, #FF6B6B 0%, #EE5A24 100%);
            color: white;
            font-family: inherit;
            padding: 0.35em;
            padding-left: 1.2em;
            font-size: 15px;
            font-weight: 500;
            border-radius: 0.9em;
            border: none;
            letter-spacing: 0.05em;
            display: flex;
            align-items: center;
            box-shadow: inset 0 0 1.6em -0.6em rgba(255, 107, 107, 0.5);
            overflow: hidden;
            position: relative;
            height: 2.8em;
            padding-right: 3.3em;
            cursor: pointer;
            text-decoration: none;
        }
        .hot-sale-btn .icon {
            background: white;
            margin-left: 1em;
            position: absolute;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 2.2em;
            width: 2.2em;
            border-radius: 0.7em;
            box-shadow: 0.1em 0.1em 0.6em 0.2em rgba(255, 107, 107, 0.3);
            right: 0.3em;
            transition: all 0.3s;
        }
        .hot-sale-btn:hover .icon {
            width: calc(100% - 0.6em);
        }
        .hot-sale-btn .icon svg {
            width: 1.1em;
            transition: transform 0.3s;
            color: #FF6B6B;
        }
        .hot-sale-btn:hover .icon svg {
            transform: translateX(0.1em);
        }

        /* 欢迎语标题 */
        .welcome-title {
            color: #1f2937;
            margin-bottom: 20px;
            font-size: 24px;
            font-weight: 600;
            letter-spacing: -0.2px;
        }

        /* 轮播区域：比例改为18:9（padding-top:50%） */
        .slideshow-container {
            width: 100%;
            position: relative;
            overflow: hidden;
            border-radius: 12px;
            margin-bottom: 30px;
            padding-top: 38%; 
        }
        .slideshow-image {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            opacity: 0;
            transition: opacity 0.8s ease-in-out;
        }
        .slideshow-image.active {
            opacity: 1;
        }

        /* 商品分类标题 */
        .section-title {
    color: #374151;
    margin: 32px 0 20px; /* 减少下边距，让热卖商品更靠近 */
    font-size: 20px;
    font-weight: 500;
    border-left: 3px solid #3b82f6;
    padding-left: 12px;
    display: flex;
    justify-content: space-between;
    align-items: flex-start; /* 改为顶部对齐 */
    background: transparent;
    position: relative;
    z-index: 1;
    height: auto; /* 确保高度自适应 */
    min-height: 30px; /* 最小高度 */
}
        
        /* 查看更多链接 */
        .view-more {
    font-size: 14px;
    color: #3b82f6;
    text-decoration: none;
    font-weight: normal;
    padding: 4px 0; /* 上下内边距，减少高度 */
    margin: 0;
    display: inline-block;
    line-height: 1;
}
        .view-more:hover {
            text-decoration: underline;
        }

        /* 商品卡片容器：与轮播图对齐（宽度100%） */
        .wrapper {
            width: 100%;
            display: flex;
            gap: 20px;
            overflow-x: auto;
            padding-bottom: 10px;
            scroll-behavior: smooth;
        }
        
        /* 热卖商品卡片样式 */
        .hot-products-wrapper {width: 100%;display: flex;gap: 15px;overflow-x: auto;
           padding: 15px 0;margin: -10px 0 20px 0; /* 负上边距，向上移动 */
           scroll-behavior: smooth;position: relative;z-index: 2;background: white; /* 确保自己的背景 */
        }

.hot-product-card {
    min-width: 240px;
    width: calc((100% - 60px) / 5);
    background: white;
    border-radius: 12px;
    overflow: hidden;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
    transition: all 0.3s ease;
    flex-shrink: 0;
    display: flex;
    flex-direction: column;
    border: 1px solid #f0f0f0;
    /* 不要设置固定高度，让内容自然撑开 */
}

.hot-product-card:hover {
    transform: translateY(-5px);
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
    border-color: #FF6B6B;
}

/* 排名徽章 */
.rank-badge {
    position: absolute;
    top: 10px;
    left: 10px;
    width: 28px;
    height: 28px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: bold;
    font-size: 13px;
    color: white;
    z-index: 2;
}

/* 商品图片区域 - 固定高度，不伸缩 */
.hot-product-img {
    position: relative;
    width: 100%;
    height: 160px; /* 固定图片高度 */
    overflow: hidden;
    background: #f8f9fa; /* 图片加载前的背景色 */
    flex-shrink: 0; /* 禁止图片区域收缩 */
}

.hot-product-img img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    transition: transform 0.3s ease;
}

.hot-product-card:hover .hot-product-img img {
    transform: scale(1.1);
}

/* 商品信息区域 - 自由伸缩 */
.hot-product-info {
    padding: 15px;
    display: flex;
    flex-direction: column;
    flex-grow: 1; /* 填充剩余空间 */
    min-height: 150px; /* 最小高度保证内容显示 */
}

/* 商品名称 - 优化显示 */
.hot-product-name {
    font-size: 14px;
    font-weight: 600;
    color: #333;
    margin-bottom: 8px;
    line-height: 1.4;
    /* 固定显示2行 */
    height: 2.8em; /* 2行 * 1.4行高 */
    overflow: hidden;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    word-break: break-word;
}

.hot-product-price {
    color: #FF6B6B;
    font-size: 16px;
    font-weight: 700;
    margin-bottom: 6px;
}

.hot-product-sales {
    color: #666;
    font-size: 12px;
    margin-bottom: 12px;
    display: flex;
    align-items: center;
    gap: 4px;
}

/* 按钮区域 */
.hot-product-actions {
    display: flex;
    gap: 8px;
    margin-top: auto; /* 将按钮推到卡片底部 */
}

.hot-btn-detail, .hot-btn-cart {
    flex: 1;
    padding: 8px 10px;
    border-radius: 6px;
    text-decoration: none;
    text-align: center;
    font-size: 12px;
    font-weight: 500;
    transition: all 0.3s ease;
    border: none;
    cursor: pointer;
    min-height: 36px;
    display: flex;
    align-items: center;
    justify-content: center;
}
    
    .hot-btn-detail {
        background: #3b82f6;
        color: white;
        border: 1px solid #3b82f6;
    }
    
    .hot-btn-detail:hover {
        background: #2563eb;
    }
    
    .hot-btn-cart {
        background: white;
        color: #FF6B6B;
        border: 1px solid #FF6B6B;
    }
    
    .hot-btn-cart:hover {
        background: #FF6B6B;
        color: white;
    }
        
        /* 单个商品卡片（核心hover动画样式） */
        .single-product {
            position: relative;
            min-width: 330px; 
            width: calc((100% - 80px) / 5);
            height: 430px;
            overflow: hidden;
            box-shadow: 0 2px 20px rgba(0, 0, 0, 0.1);
            transition: all 0.3s linear;
            border-radius: 8px;
            flex-shrink: 0; 
        }
        .single-product img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: all 0.3s linear;
        }
        .single-product:hover {
            box-shadow: 0 4px 25px rgba(0, 0, 0, 0.15);
        }
        .single-product:hover img {
            transform: scale(1.2);
        }
        .product-area {
            position: absolute;
            bottom: 0;
            right: 100%;
            width: 100%;
            text-align: center;
            background-color: rgba(0, 0, 0, 0.5);
            transition: all 0.3s linear;
            padding: 15px 0;
        }
        .single-product:hover .product-area {
            right: 0;
        }
        .product-text {
            font-family: "Audiowide", sans-serif;
            font-weight: bold;
            font-size: 18px;
            line-height: 18px;
            letter-spacing: 2px;
            margin: 10px;
            color: #fff;
        }
        .product-area a {
            text-decoration: none;
        }

        /* 响应式适配 */
        @media (max-width: 768px) {
            .container {
                padding: 16px 20px;
            }
            .single-product {
                min-width: 200px;
                height: 280px;
            }
            .hot-product-card {
                min-width: 200px;
            }
            .hot-product-img {
                height: 120px;
            }
            .welcome-title {
                font-size: 20px;
            }
            .section-title {
                font-size: 18px;
            }
            .cssbuttons-io-button, .hot-sale-btn {
                font-size: 13px;
                padding: 0.3em;
                padding-left: 1em;
                height: 2.5em;
                padding-right: 2.8em;
            }
            .top-account {
                gap: 10px;
                flex-wrap: wrap;
                justify-content: center;
            }
        }
    </style>
    <!-- 引入Audiowide字体 -->
    <link href="https://fonts.googleapis.com/css2?family=Audiowide&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <!-- 顶部账户栏（新增热卖榜单按钮） -->
        <div class="top-account">
            <!-- 购物车按钮 -->
            <a href="view_cart.jsp" class="cssbuttons-io-button">
                购物车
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
            
            <!-- 我的订单按钮 -->
            <a href="my_orders.jsp" class="cssbuttons-io-button">
                我的订单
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
            
            <!-- 新增热卖榜单按钮 -->
            <a href="hot_sale_ranking.jsp" class="cssbuttons-io-button">
                热卖榜单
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
            
            <!-- 退出登录 -->
            <a href="login.jsp" class="cssbuttons-io-button">
                退出登录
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
        
        <!-- 欢迎语 -->
        <h1 class="welcome-title">欢迎，<%= session.getAttribute("username") %></h1>

        <!-- 轮播区域（18:9比例） -->
        <div class="slideshow-container">
            <img class="slideshow-image active" src="IMG/shopping.png" alt="轮播图1"> 
            <img class="slideshow-image" src="IMG/shuiguo.png" alt="轮播图2"> 
            <img class="slideshow-image" src="IMG/bolobolo.png" alt="轮播图3"> 
            <img class="slideshow-image" src="IMG/bookpicture.png" alt="轮播图4"> 
            <img class="slideshow-image" src="IMG/zhangpeng.png" alt="轮播图5"> 
        </div>

        <!-- 热卖商品专区 -->
        <% if (!hotProducts.isEmpty()) { %>
        <div class="section-title">
            热卖商品
            <a href="hot_sale_ranking.jsp" class="view-more">查看完整榜单 ></a>
        </div>
        <div class="hot-products-wrapper" id="hotProducts">
            <%
            int rank = 0;
            for (java.util.Map<String, Object> product : hotProducts) {
                rank++;
                String productType = (String) product.get("product_type");
                int productId = (Integer) product.get("product_id");
                String productName = (String) product.get("product_name");
                int totalSold = (Integer) product.get("total_sold");
                double price = (Double) product.get("price");
                String image = (String) product.get("image");
            %>
            <div class="hot-product-card">
                <div class="rank-badge rank-<%= rank %>"><%= rank %></div>
                <div class="hot-product-img">
                    <img src="<%= image %>" alt="<%= productName %>">
                </div>
                <div class="hot-product-info">
                    <div class="hot-product-name"><%= productName %></div>
                    <div class="hot-product-price">¥<%= String.format("%.2f", price) %></div>
                    <div class="hot-product-sales">已售 <%= totalSold %> 件</div>
                    <div class="hot-product-actions">
                        <a href="product_detail.jsp?type=<%= productType %>&id=<%= productId %>" class="hot-btn-detail">查看详情</a>
                        <form action="add_to_cart.jsp" method="post" style="display: contents;">
                            <input type="hidden" name="product_type" value="<%= productType %>">
                            <input type="hidden" name="product_id" value="<%= productId %>">
                            <input type="hidden" name="product_name" value="<%= productName %>">
                            <input type="hidden" name="product_price" value="<%= price %>">
                            <input type="hidden" name="quantity" value="1">
                            <button type="submit" class="hot-btn-cart">加入购物车</button>
                        </form>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="section-title">
            热卖商品
            <a href="hot_sale_ranking.jsp" class="view-more">查看完整榜单 ></a>
        </div>
        <div style="text-align: center; padding: 40px; color: #666; background: #fafafa; border-radius: 8px; margin-bottom: 20px;">
            暂无热卖数据，快去购物吧！
        </div>
        <% } %>

        <!-- 商品分类卡片（与轮播图对齐） -->
        <div class="section-title">商品分类</div>
        <div class="wrapper">
            <%
            String[] categories = {"books", "electronics", "food_drinks", "beauty_care", "sports_outdoor"};
            String[] categoryNames = {"图书教材", "数码电子", "食品饮料", "美妆护肤", "户外运动"};
            String[] categoryImgs = {"tushu_buyerhome.jpg", "shuma_buyerhome.jpg", "food_buyerhome.jpg", "meizhuang_buyerhome.jpg", "huwai_buyerhome.jpg"};

            for (int i = 0; i < categories.length; i++) {
                String category = categories[i];
                String name = categoryNames[i];
                String img = "IMG/" + categoryImgs[i];
            %>
            <div class="single-product">
                <img src="<%= img %>" alt="<%= name %>">
                <div class="product-area">
                    <a href="browse_products.jsp?category=<%= category %>">
                        <p class="product-text"><%= name %></p>
                    </a>
                </div>
            </div>
            <%
            }
            %>
        </div>
    </div>

    <script>
        // 轮播功能
        function startSlideshow() {
            var images = document.querySelectorAll(".slideshow-image");
            var currentIndex = 0;
            setInterval(function() {
                images[currentIndex].classList.remove("active");
                currentIndex = (currentIndex + 1) % images.length;
                images[currentIndex].classList.add("active");
            }, 3000);
        }
        window.onload = startSlideshow;
        
        // 热卖商品区域滚动（可选）
        function autoScrollHotProducts() {
            const container = document.getElementById('hotProducts');
            if (!container || container.scrollWidth <= container.clientWidth) return;
            
            let scrollAmount = 0;
            const scrollSpeed = 0.5; // 滚动速度
            
            function scroll() {
                container.scrollLeft += scrollSpeed;
                scrollAmount += scrollSpeed;
                
                // 滚动到末尾时回到开头
                if (container.scrollLeft >= container.scrollWidth - container.clientWidth) {
                    container.scrollLeft = 0;
                    scrollAmount = 0;
                }
            }
            
            setInterval(scroll, 20);
        }
        
        // 如果需要自动滚动，可以取消注释下面这行
        // window.onload = function() { startSlideshow(); autoScrollHotProducts(); };
    </script>
</body>
</html>