package com.object;

public class Book extends Product {
    private String author;
    private String publisher;
    private String isbn;
    
    public Book() {
        super();
        this.setCategory("books");
    }
    
    public Book(String productCode, String productName, double price, String author) {
        super(productCode, productName, price, "books");
        this.author = author;
    }
    
    // Getter和Setter
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    
    public String getPublisher() { return publisher; }
    public void setPublisher(String publisher) { this.publisher = publisher; }
    
    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }
}