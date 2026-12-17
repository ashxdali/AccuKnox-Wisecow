#!/bin/bash

echo "=================================="
echo "       SYSTEM HEALTH REPORT"
echo "=================================="

echo ""
echo "Hostname: $(hostname)"
echo "Date: $(date)"

# CPU Load Check
echo ""
echo "---------- CPU LOAD ----------"

uptime

CPU_LOAD=$(awk '{print $1}' /proc/loadavg)
CPU_CORES=$(nproc)

echo "CPU Cores: $CPU_CORES"
echo "Current Load: $CPU_LOAD"

if awk -v load="$CPU_LOAD" -v cores="$CPU_CORES" 'BEGIN {exit !(load > cores)}'
then
    echo "WARNING: High CPU load detected!"
else
    echo "CPU Status: NORMAL"
fi

# Memory Check
echo ""
echo "---------- MEMORY USAGE ----------"

free -h

MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($2-$7)/$2*100}')

echo "Memory Usage: $MEMORY_USAGE%"

if [ "$MEMORY_USAGE" -gt 80 ]; then
    echo "WARNING: High memory usage!"
else
    echo "Memory Status: NORMAL"
fi

# Disk Check
echo ""
echo "---------- DISK USAGE ----------"

df -h /

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: $DISK_USAGE%"

if [ "$DISK_USAGE" -gt 80 ]; then
    echo "WARNING: High disk usage!"
else
    echo "Disk Status: NORMAL"
fi

# Top Processes
echo ""
echo "---------- TOP 5 PROCESSES ----------"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo ""
echo "=================================="
echo "       HEALTH CHECK COMPLETE"
echo "=================================="
