package com.servlet;

import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import com.data.ConnData;

@WebServlet("/UpdateProductServlet")
@MultipartConfig(
    maxFileSize = 5242880,      // 5MB
    maxRequestSize = 10485760,  // 10MB
    fileSizeThreshold = 0
)
public class UpdateProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        // 验证卖家登录
        HttpSession session = request.getSession();
        Integer merchantId = (Integer)session.getAttribute("user_id");
        String userType = (String)session.getAttribute("user_type");
        
        if (merchantId == null || !"seller".equals(userType)) {
            String errorMsg = java.net.URLEncoder.encode("请先登录卖家账号", "UTF-8");
            response.sendRedirect("login.jsp?error=" + errorMsg);
            return;
        }
        
        // 获取参数
        String productType = request.getParameter("product_type");
        String productIdStr = request.getParameter("product_id");
        
        if (productType == null || productIdStr == null) {
            String errorMsg = java.net.URLEncoder.encode("参数错误", "UTF-8");
            response.sendRedirect("manage_products.jsp?error=" + errorMsg);
            return;
        }
        
        int productId = Integer.parseInt(productIdStr);
        
        // 处理图片上传（可选）
        String newImagePath = null;
        try {
            Part filePart = request.getPart("product_image");
            if (filePart != null && filePart.getSize() > 0) {
                String uploadPath = getServletContext().getRealPath("") + "IMG/products";
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs();
                
                String originalFileName = filePart.getSubmittedFileName();
                originalFileName = originalFileName.replaceAll("[\\\\/:*?\"<>|]", "");
                
                File file = new File(uploadDir, originalFileName);
                try (InputStream input = filePart.getInputStream();
                     OutputStream output = new FileOutputStream(file)) {
                    byte[] buffer = new byte[1024];
                    int length;
                    while ((length = input.read(buffer)) > 0) {
                        output.write(buffer, 0, length);
                    }
                }
                newImagePath = "IMG/" + originalFileName;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        // 获取其他参数
        String subCategory = request.getParameter("sub_category");
        String productCode = request.getParameter("product_code");
        String productName = request.getParameter("product_name");
        String priceStr = request.getParameter("price");
        String stockStr = request.getParameter("stock");
        String description = request.getParameter("description");
        
        // 验证参数
        if (subCategory == null || productCode == null || productName == null || 
            priceStr == null || stockStr == null) {
            String errorMsg = java.net.URLEncoder.encode("请填写所有必填字段", "UTF-8");
            response.sendRedirect("edit_product.jsp?type=" + productType + "&id=" + productId + "&error=" + errorMsg);
            return;
        }
        
        double price = Double.parseDouble(priceStr);
        int stock = Integer.parseInt(stockStr);
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            ConnData objData = new ConnData();
            conn = objData.getConn();
            String sql = "";
            
            // 构建更新SQL（根据是否有新图片）
            if (newImagePath != null) {
                // 有更新图片
                switch(productType) {
                    case "books":
                        sql = "UPDATE books SET sub_category=?, book_code=?, book_name=?, author=?, publisher=?, isbn=?, price=?, stock=?, image=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "electronics":
                        sql = "UPDATE electronics SET sub_category=?, product_code=?, product_name=?, brand=?, model=?, color=?, warranty=?, price=?, stock=?, image=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "food_drinks":
                        sql = "UPDATE food_drinks SET sub_category=?, product_code=?, product_name=?, net_weight=?, shelf_life=?, storage_method=?, price=?, stock=?, image=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "beauty_care":
                        sql = "UPDATE beauty_care SET sub_category=?, product_code=?, product_name=?, type=?, volume=?, shelf_life=?, price=?, stock=?, image=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "sports_outdoor":
                        sql = "UPDATE sports_outdoor SET sub_category=?, product_code=?, product_name=?, suitable_scene=?, color=?, price=?, stock=?, image=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                }
            } else {
                // 无更新图片，不更新image字段
                switch(productType) {
                    case "books":
                        sql = "UPDATE books SET sub_category=?, book_code=?, book_name=?, author=?, publisher=?, isbn=?, price=?, stock=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "electronics":
                        sql = "UPDATE electronics SET sub_category=?, product_code=?, product_name=?, brand=?, model=?, color=?, warranty=?, price=?, stock=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "food_drinks":
                        sql = "UPDATE food_drinks SET sub_category=?, product_code=?, product_name=?, net_weight=?, shelf_life=?, storage_method=?, price=?, stock=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "beauty_care":
                        sql = "UPDATE beauty_care SET sub_category=?, product_code=?, product_name=?, type=?, volume=?, shelf_life=?, price=?, stock=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                    case "sports_outdoor":
                        sql = "UPDATE sports_outdoor SET sub_category=?, product_code=?, product_name=?, suitable_scene=?, color=?, price=?, stock=?, description=? WHERE id=? AND merchant_id=?";
                        break;
                }
            }
            
            pstmt = conn.prepareStatement(sql);
            int paramIndex = 1;
            
            // 设置公共参数
            pstmt.setString(paramIndex++, subCategory);
            pstmt.setString(paramIndex++, productCode);
            pstmt.setString(paramIndex++, productName);
            
            // 设置各分类特有参数
            if ("books".equals(productType)) {
                pstmt.setString(paramIndex++, request.getParameter("author"));
                pstmt.setString(paramIndex++, request.getParameter("publisher"));
                pstmt.setString(paramIndex++, request.getParameter("isbn"));
            } else if ("electronics".equals(productType)) {
                pstmt.setString(paramIndex++, request.getParameter("brand"));
                pstmt.setString(paramIndex++, request.getParameter("model"));
                pstmt.setString(paramIndex++, request.getParameter("color"));
                pstmt.setString(paramIndex++, request.getParameter("warranty"));
            } else if ("food_drinks".equals(productType)) {
                pstmt.setString(paramIndex++, request.getParameter("net_weight"));
                pstmt.setString(paramIndex++, request.getParameter("shelf_life"));
                pstmt.setString(paramIndex++, request.getParameter("storage_method"));
            } else if ("beauty_care".equals(productType)) {
                pstmt.setString(paramIndex++, request.getParameter("type"));
                pstmt.setString(paramIndex++, request.getParameter("volume"));
                pstmt.setString(paramIndex++, request.getParameter("shelf_life"));
            } else if ("sports_outdoor".equals(productType)) {
                pstmt.setString(paramIndex++, request.getParameter("suitable_scene"));
                pstmt.setString(paramIndex++, request.getParameter("color"));
            }
            
            pstmt.setDouble(paramIndex++, price);
            pstmt.setInt(paramIndex++, stock);
            
            if (newImagePath != null) {
                pstmt.setString(paramIndex++, newImagePath);
            }
            
            pstmt.setString(paramIndex++, description);
            pstmt.setInt(paramIndex++, productId);
            pstmt.setInt(paramIndex, merchantId);
            
            int result = pstmt.executeUpdate();
            
            if (result > 0) {
                String successMsg = java.net.URLEncoder.encode("商品更新成功！", "UTF-8");
                response.sendRedirect("manage_products.jsp?type=" + productType + "&success=" + successMsg);
            } else {
                String errorMsg = java.net.URLEncoder.encode("更新失败或无权操作", "UTF-8");
                response.sendRedirect("edit_product.jsp?type=" + productType + "&id=" + productId + "&error=" + errorMsg);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            String errorMsg = java.net.URLEncoder.encode("数据库错误：" + e.getMessage(), "UTF-8");
            response.sendRedirect("edit_product.jsp?type=" + productType + "&id=" + productId + "&error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = java.net.URLEncoder.encode("系统错误：" + e.getMessage(), "UTF-8");
            response.sendRedirect("edit_product.jsp?type=" + productType + "&id=" + productId + "&error=" + errorMsg);
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}