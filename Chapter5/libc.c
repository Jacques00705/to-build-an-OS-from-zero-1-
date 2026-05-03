//使用c语言扩展内核
#include "stringio.h"
#define BUFLEN 16

extern void clearScreen();
extern void powerOFF();
extern void systime();


//系统启动界面
void startUp(){

    clearScreen();

    char* title = "MyOS v1.1";
    char* subtitle = "Designed by ...";
    char* copyright = "copyleft by GNU";
    char* hint = "System is ready. Press ENTER to start shell.";
    printInOS(title,strlen(title),5,23);
    printInOS(subtitle,strlen(subtitle),6,29);
    printInOS(copyright,strlen(copyright),8,35);
    printInOS(hint,strlen(hint),15,11);
}

//打印shell提示符
void promptString(){
    char* pmt_string = "MyOS #";
    print(pmt_string);
}

void showHelp(){
    char* help_str = 
    "Shell for MyOS, version 1,1 - on x86 PC \r\n"
    "This is a shell which is used for MyOS. These shell commands are defined as follows. Use `help` to see the list \r\n"
    "\r\n"
    "clear - clear the terminal\r\n"
    "time - get current time\r\n"
    "drawpic - draw a animated pic\r\n"
    "poweroff - forceshutdown the machine\r\n";

    print(help_str);
}

void shell(){
    clearScreen();
    showHelp();
    char cmdstr[BUFLEN +1] = {0};
    char cmd_fstword[BUFLEN +1] = {0};

    enum command {help, clear, time, drawpic,poweroff};

    char* commands[] = {"help", "clear", "time", "drawpic", "poweroff"};

    while(1){
        promptString();
        readToBuf(cmdstr,BUFLEN);
        getFirstWord(cmdstr,cmd_fstword);

        if (strcmp(cmd_fstword,commands[clear]) == 0){
            clearScreen();
        }else if (strcmp(cmd_fstword,commands[help]) == 0){
            showHelp();
        }else if (strcmp(cmd_fstword,commands[poweroff]) == 0){
            powerOFF();
        }else if (strcmp(cmd_fstword,commands[time]) == 0){
            systime();
        }else{
            if(cmd_fstword[0] != '\0'){
                char* errMsg = ": command not found\r\n";
                print(cmd_fstword);print(errMsg);
            }
        }



    }



}


