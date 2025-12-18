<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书信息录入</title>
    <script src="JS/jquery-3.7.1.js" > </script>
    <script>
   
           function isSubmit()
        {
        	 
        	var d,  y, m, d;
        	var a=$("#count".val());
        	alert(a);
        	d=$("#date").val();
        	if(d.length==10)
        	{
        	     y=parseInt(d.substring(0,4)); alert(y);
        	     m=parseInt(d.substring(5,7)); alert(m);
        	     d=parseInt(d.substring(8,10)); alert(d);
              	if (!( (y>=1000&&y<=9999) && (m>=1&&m <= 12) &&(d>=1 && d<=31)))
        		
        		{ alert("日期格式不正确"); return false;}
        	}
        	else
            	{	alert("日期输入不正确"); return false;}
        	  
              	return true;
        }
    </script>
</head>
<body>
    <h1>图书信息录入</h1>
    <form action="process.jsp" method="post"   onsubmit = "return isSubmit()">
        <label for="code">书目编号:</label><br>
        <input type="text" id="code" name="code" required><br><br>
    
        <label for="title">书名:</label><br>
        <input type="text" id="title" name="name" required><br><br>

        <label for="author">作者:</label><br>
        <input type="text" id="author" name="author" required><br><br>

        <label for="isbn">ISBN:</label><br>
        <input type="text" id="isbn" name="isbn" required><br><br>

        <label for="year">出版年份:</label><br>
        <input type="date" id="year" name="date" required><br><br>

       <label for="count">库存数量:</label><br>
        <input type="number" id="count" name="count" required><br><br>
        
        <label for="price">书目价格:</label><br>
        <input type="text" id="price" name="price" required><br><br>
        
        <label for="picture">封面照片:</label><br>
        <input type="file" id="picture" name="picture" required><br><br>
        
        <label for="publisher">出版社:</label><br>
        <input type="text" id="publisher" name="publisher" required><br><br>

        <input type="submit" value="提交">
    </form>
</body>
</html>