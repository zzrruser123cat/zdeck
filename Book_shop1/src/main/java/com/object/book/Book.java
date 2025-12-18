package com.object.book;

public class Book {
	private String code,author,name,isbn,date,publisher,picture;
	private int count;
	private float price;
	
	public Book()
	{
		
	}

	public Book(String code,String author,String name,String isbn,int count,float price,String date,String publisher,String picture)
	{
		
	}
	public Book(String code, String author, String name, String isbn, String date, String publisher, String picture,
			int count, float price) {
		super();
		this.code = code;
		this.author = author;
		this.name = name;
		this.isbn = isbn;
		this.date = date;
		this.publisher = publisher;
		this.picture = picture;
		this.count = count;
		this.price = price;
	}

	public String getCode() {
		return code;
	}

	public void setCode(String code) {
		this.code = code;
	}

	public String getAuthor() {
		return author;
	}

	public void setAuthor(String author) {
		this.author = author;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getIsbn() {
		return isbn;
	}

	public void setIsbn(String isbn) {
		this.isbn = isbn;
	}

	public String getDate() {
		return date;
	}

	public void setDate(String date) {
		this.date = date;
	}

	public String getPublisher() {
		return publisher;
	}

	public void setPublisher(String publisher) {
		this.publisher = publisher;
	}

	public String getPicture() {
		return picture;
	}

	public void setPicture(String picture) {
		this.picture = picture;
	}

	public int getCount() {
		return count;
	}

	public void setCount(int count) {
		this.count = count;
	}

	public float getPrice() {
		return price;
	}

	public void setPrice(float price) {
		this.price = price;
	}
	
	

}
