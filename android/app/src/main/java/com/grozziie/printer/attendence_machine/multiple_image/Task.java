package com.grozziie.printer.attendence_machine.multiple_image;

class Task implements Runnable {
    private String taskName;
    public Task(String taskName) {
        this.taskName = taskName;
    }
    @Override
    public void run() {
        performTask();
    }
    public void performTask() {
        System.out.println(taskName + " is running...");
        try {
            Thread.sleep(300);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
        System.out.println(taskName + " completed.");
    }
}