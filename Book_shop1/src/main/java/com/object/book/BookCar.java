package com.object.book;

import java.util.*;
import java.util.Map.Entry;

	

	public class BookCar {
		private String bookCode;
		private String bookAmount;
		//private Hashtable<String,Book> car=new Hashtable<String,Book>();
		//private HashMap<String,Book> car=new HashMap<String,Book>(); //用泛型声明了购物车了的商品键值类型，前面是键，后面是值，类型反过来也是可以的。这里的设计是为了简化统计
		private HashMap<Book,String> car=new HashMap<Book,String>();
		public BookCar()
		{ 
		}
		public void setBookCode(String s)
		{
			this.bookCode=s;
		}
		public void setBookAmount(String s)
		{
			this.bookAmount=s;
		}
		public String getBookCode()
		{
			return bookCode;
		}
		public String getAmount()
		{
			return bookAmount;
		}
		public synchronized void addCar(Book book) 
		{ 
			/*
			if(car!=null)
			{
				Iterator <Entry<String,Book>> getCar= car.entrySet().iterator();
				while (getCar.hasNext())
			    	
			    {
			        Entry<String,Book> entry=getCar.next();
			    	Book item = (Book)entry.getValue();
			    	if(book==item)
			       {
			    		//String mount=(String)entry.getKey();
			    		modifyCar(getAmount(),book);
			        	}
			    	else
			    		car.put(getAmount(), book);  //把买书的数量作为键了，这样不是很好。也可以把book作为键，取的时候分别是getKey()和getValue()
	
			    }
			}
				else  */
			System.out.println(car.containsKey(book));
			if(car.containsKey(book))
			{
				delCar(book);
				System.out.println("del");
			//	modifyCar(bookAmount,book);
				 car.put(book,bookAmount);
			}
			else
			//		car.put(bookAmount, book);  //把买书的数量作为键了，这样不是很好。也可以把book作为键，取的时候分别是getKey()和getValue()
			  car.put(book,bookAmount);
			System.out.println("aaaaaaaa");
		}
		public synchronized void delCar(Book s)
		{
		//	car.remove(s);
			car.remove(s);
		}
		public synchronized void modifyCar(String s,Book sa)
		{
		//	car.replace(s, sa);
			car.replace(sa, s);
		}
	//   public HashMap<String,Book > listCar()
		public HashMap<Book,String > listCar()
	   {
		   return car;
	   }
		
		//  xinzhneg
		 public synchronized void clearCar() {
		        car.clear();
		        System.out.println("购物车已清空");
		    }
		    
		    // 获取购物车中商品总数（不是种类数）
		    public int getTotalItems() {
		        int total = 0;
		        for (String amount : car.values()) {
		            try {
		                total += Integer.parseInt(amount);
		            } catch (NumberFormatException e) {
		                // 如果数量不是数字，跳过
		            }
		        }
		        return total;
		    }
		    
		    // 计算购物车总金额
		    public double getTotalPrice() {
		        double total = 0;
		        for (Map.Entry<Book, String> entry : car.entrySet()) {
		            Book book = entry.getKey();
		            String amountStr = entry.getValue();
		            try {
		                int amount = Integer.parseInt(amountStr);
		                total += amount * book.getPrice();
		            } catch (NumberFormatException e) {
		                // 如果数量不是数字，跳过
		            }
		        }
		        return total;
		    }
		    
		    // 检查购物车是否为空
		    public boolean isEmpty() {
		        return car.isEmpty();
		    }
		
		

	}
