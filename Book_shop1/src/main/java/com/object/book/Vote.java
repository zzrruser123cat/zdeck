package com.object.book;

public class Vote {
	
	private int choice;
	private int bcount;
	private int[] ticket;
	
	public Vote()
	{
		int i;
		ticket=new int[10];
		for(i=0;i<10;i++)
			ticket[i]=0;
		
	}

	public int getChoice() {
		return choice;
	}

	public void setChoice(int choice) {
		this.choice = choice;
	}

	public int getBcount() {
		return bcount;
	}

	public void setBcount(int bcount) {
		this.bcount = bcount;
	}

	public int[] getTicket() {
		
		ticket[choice]++;
		return ticket;
	}

	public void setTicket() {
		
		
		
	}
	

}
