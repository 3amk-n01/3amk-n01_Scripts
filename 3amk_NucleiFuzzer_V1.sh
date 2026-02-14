#!/bin/bash

#	Disclaimer: This script is provided for informational purposes only and without warranty. The author is not liable for any  damages #or losses resulting from its use. The user assumes all responsibility for the script's use and its impact on the system. This #script is not intended for malicious purposes.
#


# color codes
BOLD='\e[1m'
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color


logo(){
echo -e "
  
  
	================================================================================================================
		3amk_NucleiFuzzer_V1.sh
						V 1.0
	================================================================================================================
  ${GREEN}
		 Make sure you install nuclei befor use this script.
		 	
		 	[+] https://github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
		 	
		 	
				                           
 ${NC}"
}



fuzz(){

##############################################
###############      Fuzzing    ##############
##############################################


		
	 if [[ -d "./manual_Test_result" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove manual_Test_result old dir ? [y/n]"
		read -p "-> " what
		
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r manual_Test_result
	   	 mkdir manual_Test_result
	   	 #mkdir -p manual_Test_result
	   fi
	 	else   
	  	 mkdir manual_Test_result 
	  	 #mkdir -p manual_Test_result

		fi	

	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"

	echo -e "${GREEN}\n [+]       <  [+] ---> Start Of Hunting <----  [+]  >         [+] \n\n${NC}"
		
	
	cat  $filename | /root/go/bin/gf xss >> manual_Test_result/xss_ends.txt
	cat  $filename | /root/go/bin/gf sqli >> manual_Test_result/sqli_ends.txt
	cat  $filename | /root/go/bin/gf redirect >>  manual_Test_result/redirect_ends.txt
	cat  $filename | /root/go/bin/gf idor >> manual_Test_result/idor_ends.txt
	cat  $filename | /root/go/bin/gf lfi >> manual_Test_result/lfi_ends.txt
	cat  $filename | /root/go/bin/gf rce >> manual_Test_result/rce_ends.txt
	cat  $filename | /root/go/bin/gf ssrf >> manual_Test_result/ssrf_ends.txt
	
	echo -e "${GREEN}\n [+]       <  [+] ---> Params To Manual Testing <----  [+]  >       [+] \n\n${NC}"
	#tree manual_Test_result/

		
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei xss Test * > .....         [+] \n\n${NC}"
	cat  $filename | /root/go/bin/gf xss | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags xss -o nuclei_xss.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei sqli Test * > .....         [+] \n\n${NC}"
	cat  $filename | /root/go/bin/gf sqli | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags sqli -o nuclei_sqli.txt
	 
	echo -e "${GREEN}\n [+]         ..... < * nuclei redirect Test * > .....         [+] \n\n${NC}"
	cat  $filename | /root/go/bin/gf redirect | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags redirect -o  nuclei_redirect.txt
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei LFI Test * > .....         [+] \n\n${NC}" 
	cat  $filename | /root/go/bin/gf lfi | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags lfi,rfi -o  nuclei_lfi_rfi.txt
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei RCE Test * > .....         [+] \n\n${NC}" 
	cat  $filename | /root/go/bin/gf rce | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags cmdi -o  nuclei_cmdi.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei SSRF Test * > .....         [+] \n\n${NC}"
	cat  $filename | /root/go/bin/gf ssrf | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags ssrf -o  nuclei_ssrf.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei XXE Test * > .....         [+] \n\n${NC}"
	cat  $filename | /root/go/bin/gf xxe | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags xxe -o  nuclei_xxe.txt


	echo -e "${GREEN}\n [+]       <  [+] ---> Done <----  [+]  >       [+] \n\n${NC}"
	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"

}


main(){
  clear
  logo

  if [ -z "$filename" ]; then
    usage
  fi
   
  fuzzdir=Nuclei-Fuzz-Results-$(date +"%Y-%m-%d")
  filename=$1
  
  #echo -e "${BOLD}${GREEN} Do u want to remove old directory ? [y/n]"
  #read -p "-> " rate

  
  #echo -e "${BOLD}${GREEN} Do u want to add Custume headers ? [y/n]"
  #read -p "-> " headers
 
  if [ -d "./$fuzzdir" ];then
    
    echo " Directory [ $fuzzdir ] Exist :"
    echo -e "${BOLD}${RED} Do u want to remove old directory ? [y/n]"
    read -p "-> " what
    if [[ $what == "y" ]] || [[ $what == "Y" ]];then
    echo -e  "\n ====================================\n"

    rm -r "$fuzzdir"
    mkdir "$fuzzdir" && cd "$fuzzdir"
    fi
    
  else
    
    mkdir "$fuzzdir" && cd "$fuzzdir"
  fi
  

  fuzz $filename

  echo -e "${RED}\n [+] ..... <<< Finisd >>> ..... [+] \n${NC}"
}


logo

usage(){
if [[ -z $@ ]]; then
  echo -e  "\n ====================================\n"
  echo -e  
  echo -e "${RED} [ + ] Error: No File Specified. \n${NC}"
  echo -e "${RED} [ i ] Usage: ./3amk_NucleiFuzzer_V1.sh  <The File That Contains URL-Params>\n${NC}"
  echo -e  
  echo -e  "\n ====================================\n"
  exit 1
fi
}

main $1
