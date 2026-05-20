#!/bin/bash
SOURCE_LOG="/var/log/nginx/access.log"
LOG_DIR="/var/log/task15"
mkdir -p  "$LOG_DIR"

tail -n 0 -F "$SOURCE_LOG" | awk -v dir="$LOG_DIR" '
BEGIN {
    all = dir "/all_logs.log";
    clean = dir "/clean_logs.log";
    e500 = dir "/code_500.log";
    e400 = dir "/code_400.log";
    e300 = dir "/code_300.log";
    e200 = dir "/code_200.log";
}
{

    print $0 >> (all); fflush(all);
    cmd = "stat -c%s " all
    cmd | getline size; close(cmd)

    if (size > 512000) {
        close(all)
        system("truncate -s 0 " all)
        system("date +\"%Y-%m-%d %H:%M:%S\" >> " clean)
        print "Файл очищен" >> clean; fflush(clean)
    }

        status = $9;

        if (status >= 500 && status <=599) {
                print $0 >> e500;
                fflush(e500);
        }
        else if (status >=400 && status <= 499) {
                print $0 >> e400;
                fflush(e400);
        }
        else if (status >=300 && status <=399)
        {
                print $0 >> e300;
                fflush(e300);
        }
        else if (status >=200 && status <=299)
        {
                print $0 >> e200;
                fflush(e200);
        }
}'