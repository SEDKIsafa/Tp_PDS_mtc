commandes d'execution :  
xterm -e "./mtc_server 3000" &
xterm -e "./mtc_client localhost 3000 malak" &
xterm -e "./mtc_client localhost 3000 safa " &
ps aux | grep mtc_client  
watch "ps aux | grep mtc_client"  
killall mtc_client  
pkill mtc_ ?  