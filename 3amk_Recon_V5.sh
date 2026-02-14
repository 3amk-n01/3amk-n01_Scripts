#!/bin/bash

#	Disclaimer: This script is provided for informational purposes only and without warranty. The author is not liable for any  damages #or losses resulting from its use. The user assumes all responsibility for the script's use and its impact on the system. This #script is not intended for malicious purposes.
#


BOLD='\e[1m'
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

#excluded_extentions="png,jpg,gif,jpeg,swf,woff,svg,pdf,json,css,js,webp,woff,woff2,eot,ttf,otf,mp4,txt"
#rate=
#headers=



logo(){
echo -e "
  
  
	================================================================================================================
		3amk_Recon_V3.sh
						V 5.0
	================================================================================================================
  ${GREEN}
		 This Tool Depend on [ the following apps ] make sure you install them befor use this script.
		 	
		 	 
		
		[+] subfinder  assetfinder  httpx naabu urlfinder katana qsreplace uro
	
				                           
 ${NC}"
}



Recon_fun(){

##############################################
###############      Recon      ##############
##############################################

	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"
	
	echo -e "${GREEN}\n\n [+] ---> Start Recon <----  [+]  \n\n${NC}"
	
	if [[ -d "./subs" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove subs old dir ? [y/n]"
		read -p "-> " what
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r subs
	   	 mkdir subs && cd subs
	   	 
	   	 else 
	   	 	cd subs
		fi
	   
	  else   
	  	 mkdir subs && cd subs

	  fi

	
	echo -e "${GREEN}  [+] --->  subfinder  <----  [+]   ${NC}"
	/root/go/bin/subfinder -rl 50 -all --recursive -r /root/resolvers.txt -d $domain  | tee -a subs.txt
	#/root/go/bin/amass enum --passive -d $domain | tee -a subs.txt
	#/root/go/bin/amass enum --active -norecursive -noalts -d $domain | tee -a subs.txt
 
 	echo -e "${GREEN}  [+] --->  crt.sh  <----  [+]   ${NC}"
        curl -s "https://crt.sh/?q=%.$domain&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u | tee -a subs.txt
        curl -s "https://crt.sh/?q=%.%.$domain&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u | tee -a subs.txt
        curl -s "https://crt.sh/?q=%.%.%.$domain&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u | tee -a subs.txt
        curl -s "https://crt.sh/?q=%.%.%.%.$domain&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u | tee -a subs.txt
        
 	echo -e "${GREEN}  [+] --->  rapiddns.io  <----  [+]   ${NC}"
 	curl -s "https://rapiddns.io/subdomain/$domain?full=1" | grep -oP '(?<=<td>)[^<]+'  | grep -i "$domain" | tee  -a subs.txt 
 	
 	echo -e "${GREEN}  [+] --->  assetfinder  <----  [+]   ${NC}"
 	assetfinder --subs-only $domain | tee  -a subs.txt
 	
 	echo -e "${GREEN}\n  [+] --->  alienvault  <----  [+]   \n${NC}"
	curl -s "https://otx.alienvault.com/api/v1/indicators/hostname/$domain/passive_dns" | jq -r '.passive_dns[]?.hostname' | grep -E "^[a-zA-Z0-9.-]+\.$domain" | sort -u | tee  -a subs.txt
	
	
	echo -e "${GREEN}\n  [+] --->  urlscan  <----  [+]   \n${NC}"
	curl -s "https://urlscan.io/api/v1/search/?q=domain:$domain&size=10000" | jq  -r '.results[]?.page?.domain' |  grep -E "^[a-zA-Z0-9.-]+\.$domain" | sort -u | tee  -a subs.txt
	
	
	echo -e "${GREEN}\n  [+] --->  archive.org  <----  [+]   \n${NC}"
	curl -s "http://web.archive.org/cdx/search/cdx?url=*.$domain/*&output=text&fl=original&collapse=urlkey" | sed -e 's_https*://__' -e "s/\/.*//" | sort -u | tee  -a subs.txt

 	echo -e "${GREEN}\n  [+] --->  warp up  <----  [+]   \n${NC}"
	cat subs.txt | sort -u | grep -i "$domain" | tee  -a all-subs.txt
	
	
	echo -e "${GREEN}\n  [+] --->  HTTPX  <----  [+]   \n${NC}"
	cat all-subs.txt | /root/go/bin/httpx -td -sc -fr -title -ip -rl 10 -t 2 -r /root/resolvers.txt -random-agent -o alive-subs-HTTPX.txt
	
	cat alive-subs-HTTPX.txt | awk '{print $1}' > alive-subs.txt

	echo -e "${GREEN}\n  [+] ---> DNS Bruteforce   <----  [+]   \n${NC}"
	#/root/go/bin/shuffledns -mode bruteforce -t 100 -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-20000.txt  -d $domain -r /root/resolvers.txt -o shuffledns_res_out.txt
	#altdns -i all.txt -o data_output -w ~/tools/recon/patterns.txt -r -s results_output.txt
	
	echo -e "${GREEN}\n  [+] ---> FFUF Host Brute  <----  [+]   \n${NC}"
	#cat all-subs.txt | sort -u | tr "." "\n" | sort -u | tee host-words.txt
	#ffuf -w host-words.txt -u https://ip/ -H "Host: FUZZ.$domain" -mc 200 -o ffuf-Host-res.txt
	
	
	echo -e "${GREEN}\n  [+] ---> IP/Ports Enumeration  <----  [+]   \n${NC}"
	
	cat alive-subs-HTTPX.txt  | grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b" | sort -u | tee ips-online.txt
	#/root/go/bin/naabu  -c 2 -rate 10 -exclude-ports 25  -top-ports 1000 -r /root/resolvers.txt -l ips-online.txt -o naabu-ports-scan.txt
	#/root/.cargo/bin/rustscan -b 10 --range 1-1000 --scan-order "Random" -e 25 --resolver /root/resolvers.txt -a 'ips-online.txt' -- -sV 
	
	cd ../
	
	echo -e "${GREEN}\n\n  [+] --->  Finish Recon  <----  [+]   \n\n ${NC}"

echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"



}



Urls(){

##############################################
###############	      Urls()   ###############
##############################################
	

	if [[ -d "./urls" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove urls old dir ? [y/n]"
		read -p "-> " what
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Urls Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r urls
	   	 mkdir urls && cd urls
	   	 
	   	 else 
	   	 	cd urls
		fi
	   
	  else   
	  	 mkdir urls && cd urls

	  fi
	  
	echo -e "${GREEN}\n [i] ..... < * urlfinder  * > ..... [i] \n\n${NC}"

	/root/go/bin/urlfinder -d $domain -f woff,css,png,svg,jpeg,gif,jpg,woff2,swf,ico,tif,tiff,pdf,svg,webp,avif,apk -all -rl 10 -o uf-urls.txt 
	cat uf-urls.txt | grep -vaE "utm__next|utm_source|wp-content|wp-includes|jquery|gtm" | sort -u | tee -a f-urls.txt 

	echo -e "${GREEN}\n [i] ..... < * katana  * > ..... [i] \n\n${NC}"

	/root/go/bin/katana -jc -jsl -rl 10 -d 2 -c 1 -ef woff,css,png,svg,jpeg,gif,jpg,woff2,webp,avif,apk -u $domain -o kat-urls-params.txt
	cat kat-urls-params.txt | grep -vaE "utm_source|wp-content|wp-includes|jquery|gtm" | sort -u | tee -a f-urls.txt
	
	
	echo -e "${GREEN}\n [i] ..... < * httpx  * > ..... [i] \n\n${NC}"   

	cat f-urls.txt | sort -u | grep -a ".js$" |/root/go/bin/httpx  -mc 200 -r /root/resolvers.txt  -random-agent -threads 1 -rl 10  | tee  live-js-urls.txt 
	
	cat f-urls.txt | grep -a "=" | sed 's/=.*/=/' | /root/go/bin/qsreplace fuzz | uro | /root/go/bin/httpx -r /root/resolvers.txt  -mc 200 -random-agent  -threads 1 -rl 10  | tee  param-urls.txt
	


	cd ..
	
	
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"

	
}




Low-hanging(){

##############################################
############### Low-hanging()   ##############
##############################################	
	

	
	   if [[ -d "./urls" ]];then
	 	if [[ -d "./Sensitive_Data" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove Sensitive_Data old dir ? [y/n]"
		read -p "-> " what
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Sensitive_Data Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r Sensitive_Data
	   	 mkdir Sensitive_Data && cd Sensitive_Data
	   	 
	   	 else 
	   	 	cd Sensitive_Data
		fi
	   
	  else   
	  	 mkdir Sensitive_Data && cd Sensitive_Data

	  fi	
	 	
	 	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"
	
	echo -e "${GREEN}\n [i] ..... < * Find If Sensitive Data * > ..... [i] \n\n${NC}"
    	
    	echo -e "${GREEN}\n [+] ..... < * Find If leaked Sensitive Files * > ..... [+] \n\n${NC}"
    	
	cat ../urls/f-urls.txt | grep -aE "\.log|\.cache|\.secret|\.db|\.backup|\.json|\.gz|\.rar|\.zip|\.config|\.conf" >> Sens_Files.txt
	
	
	echo -e "${GREEN}\n [+] ..... < * nuclei exposures * > ..... [+] \n\n${NC}"
	/root/go/bin/nuclei  -t /root/nuclei-templates/http/exposures/ -rl 10 -bs 2 -c 2 -l  ../urls/live-js-urls.txt -o nuclei_exposures.txt
	

	echo -e "${RED}\n [+] ..... < Done Find If leaked Sensitive Data > ..... [+]${NC} \n"
	
	cd .. 
	
	else   
	  
	  echo -e "${RED}\n [+] ..... < No ${YELLOW}Urls Dir${NC} existed > ..... [+]${NC} \n"

	fi	
	


echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"	

}




Hunting(){

##############################################
###############      Hunting    ##############
##############################################


		if [[ -d "./urls" ]];then
	 	if [[ -d "./Hunt_result" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove Hunt_result old dir ? [y/n]"
		read -p "-> " what
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r Hunt_result
	   	 mkdir Hunt_result 
	   	 mkdir -p Hunt_result/manual
	   	fi
	 	else   
	  	 mkdir Hunt_result 
	  	 mkdir -p Hunt_result/manual

		fi	
	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"

	echo -e "${GREEN}\n [+]       <  [+] ---> Quick Hunting <----  [+]  >         [+] \n\n${NC}"
		
	
	
	cat  urls/param-urls.txt | /root/go/bin/gf xss >> Hunt_result/manual/xss_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf sqli >> Hunt_result/manual/sqli_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf redirect >>  Hunt_result/manual/redirect_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf idor >> Hunt_result/manual/idor_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf lfi >> Hunt_result/manual/lfi_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf rce >> Hunt_result/manual/rce_ends.txt
	cat  urls/param-urls.txt | /root/go/bin/gf ssrf >> Hunt_result/manual/ssrf_ends.txt
	
	echo -e "${GREEN}\n [+]       <  [+] ---> Params To Manual Testing <----  [+]  >         [+] \n\n${NC}"
	tree Hunt_result/manual/

	
				
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei xss Test * > .....         [+] \n\n${NC}"
	cat  urls/param-urls.txt | /root/go/bin/gf xss | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags xss -o  Hunt_result/nuclei_xss.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei sqli Test * > .....         [+] \n\n${NC}"
	cat  urls/param-urls.txt | /root/go/bin/gf sqli | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags sqli -o  Hunt_result/nuclei_sqli.txt
	 
	echo -e "${GREEN}\n [+]         ..... < * nuclei redirect Test * > .....         [+] \n\n${NC}"
	cat  urls/param-urls.txt | /root/go/bin/gf redirect | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags redirect -o  Hunt_result/nuclei_redirect.txt
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei LFI Test * > .....         [+] \n\n${NC}" 
	cat  urls/param-urls.txt | /root/go/bin/gf lfi | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags lfi,rfi -o  Hunt_result/nuclei_lfi_rfi.txt
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei RCE Test * > .....         [+] \n\n${NC}" 
	cat  urls/param-urls.txt | /root/go/bin/gf rce | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags cmdi -o  Hunt_result/nuclei_cmdi.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei SSRF Test * > .....         [+] \n\n${NC}"
	cat  urls/param-urls.txt | /root/go/bin/gf ssrf | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags ssrf -o  Hunt_result/nuclei_ssrf.txt 
	
	echo -e "${GREEN}\n [+]         ..... < * nuclei XXE Test * > .....         [+] \n\n${NC}"
	cat  urls/param-urls.txt | /root/go/bin/gf xxe | /root/go/bin/nuclei -rl 10 -bs 2 -c 2 -dast -tags xxe -o  Hunt_result/nuclei_xxe.txt

	echo -e "${YELLOW}\n\n ===========================================================\n\n${NC}"


		echo -e "${RED}\n [+] ..... < Done Hunt > ..... [+] \n${NC}"
	
	else   
	  
	  echo -e "${RED}\n [+] ..... < No ${YELLOW}Urls Dir${NC} existed > ..... [+]${NC} \n"

	fi	
	
	
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"
echo -e "${RED}\n [+].......................................................................................[+] \n${NC}"


}


Start()
{
 	
	  if [[ -d "./$recon_dir" ]];then
	  
	   	echo -e "${BOLD}${RED} Remove recon old dir ? [y/n]"
		read -p "-> " what
		if [[ $what == "y" ]] || [[ $what == "Y" ]];then
		 echo -e  "\n ====================================\n"
	   	 echo -e  
	   	 echo -e "${RED} [ i ] Directory exist .. \n${NC}"
	   	 echo -e "${RED} [ i ] remove old directory \n${NC}"
	   	 echo -e  
	   	 echo -e  "\n ====================================\n"

	    	 rm -r "$recon_dir"
	   	 mkdir "$recon_dir" && cd "$recon_dir"
	   	 
	   	 else 
	   	 	cd "$recon_dir"
		fi
	   
	  else   
	  	 mkdir "$recon_dir" && cd "$recon_dir"

	  fi
 }

Usage()
{	
	echo -e "\n ==============================================================================\n"
	echo -e     "${YELLOW}	Usage : ${GREEN}${0}  ${RED}-d${NC}  ${RED}${BOLD}example.com${NC}  [${RED}${BOLD}options${NC}]" ${NC}
	echo -e		
	echo -e "\n ==============================================================================\n"
	echo -e "	${RED}${BOLD}options : ${NC} \n"
	echo -e " =============================================================================="
	echo -e "			[ ${RED}-a${NC} ]  ➜   ${GREEN} Try all available options  ${NC} "
	echo -e "			[ ${RED}-s${NC} ]  ➜   ${GREEN} Subdomain enumeration only ${NC} "
	echo -e "			[ ${RED}-u${NC} ]  ➜   ${GREEN} Collects urls only		${NC}"
	echo -e "			[ ${RED}-l${NC} ]  ➜   ${GREEN} Low-hanging hunts only     ${NC} "
	echo -e "			[ ${RED}-f${NC} ]  ➜   ${GREEN} Deep Hunting  only         ${NC} "
	echo -e "\n ==============================================================================\n"
}



logo

if  [[ -z $@ ]]  || [[ -z ${1} ]] || [[ ${1} == "-h" ]] || [[ ${1} == "--help" ]] || [[ -z ${2} ]] || [[ -z ${3} ]];then
	Usage	
fi

while getopts "d:asulfh" option; do
   
   case $option in
		
	 d ) # Domain
		 export domain=$2
	 	 export dir_name=$(echo $domain | cut -d "/" -f 3)
	 	 export recon_dir=$dir_name-$(date +"%Y-%m-%d")
	 	 #export out_of_scope=" "
	 	 continue
		 ;;  	
	      
	a ) # Try all available options
		Start
		Recon_fun 
	 	Urls 
		Low-hanging
	 	Hunting
	 	shift
		continue
		;;
		 
	 s ) # Subdomain enumeration only
	 	Start
		Recon_fun
		shift
		continue
		;;
		 
	 u ) # Collects urls only 
		Start
		Urls
		shift
		continue
		;;
		 
	 l ) # Low-hanging hunts only
		Start
		Low-hanging
		shift
		continue
		;;
		 
	 f ) # Deep Hunting  only 
		Start
		Hunting
		shift
		continue
		;;
	    
	  h ) # display Usage
		Usage
		exit;;
	
	       
   esac
done

if [ -z "$domain" ]; 
then

    echo -e "[ ${RED}[!] Please specify a domain after (-d )${NC} ]\n"
    exit 1
fi

