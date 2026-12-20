#!/bin/bash
#################################################################################
#	BASH program for downloading and parse grib2 files for weather forecasts
#	Thanks to NOAA - http://nomads.ncep.noaa.gov
#
#	by Remo Tomasi
#################################################################################

set -euo pipefail

# Check if coord.py is in the same directory
if [ ! -f "coord.py" ]; then
    echo "Error: coord.py not found in the same directory"
    exit 1
fi

set -o errexit # when a command fails, bash exits instead of continuing with the rest of the script

# Check if the coordinates are provided
if [[ "${1-}" =~ ^-*h(elp)?$ ]]; then
    echo 'Usage: ./ngrib.sh latitude longitude
(i.e.: ./ngrib.sh 60.75 21.34)
This is an awesome bash script to download and parse grib2 files for weather forecasts.

'
    exit
fi

if [[ $# -ne 2 ]]; then
    echo "Uso: $0 <param1> <param2>" >&2
    exit 1
fi

# p1="$1"
# p2="$2"

#echo -e "Insert latitude and longitude separated by spaces (i.e.: 60.75 21.34)"
#read lat lon
lat=$1
lon=$2

# Execute Python and capture the output - The real NOAA coordinates
output=$(python3 coord.py "$lat" "$lon") || {
    echo "Errore nello script Python" >&2
    exit 1
}

# Read the two lines into two variables
{ read -r r1; read -r r2; } <<< "$output"

# calculation of the coordinates of the square area
printf "OLD ones:\n"
printf "lat: %s\n" "$lat"
printf "lon: %s\n" "$lon"
printf "\n"
printf "NEW ones:\n"
printf "r1: %s\n" "$r1"
printf "r2: %s\n" "$r2"
printf "\n"

lat1=`echo $r1+0.1| cut -d':' -f2 | bc`
lat2=`echo $r1-0.1| cut -d':' -f2 | bc`
lon1=`echo $r2+0.1| cut -d':' -f2 | bc`
lon2=`echo $r2-0.1| cut -d':' -f2 | bc`

#save lat and lon in coordinates file in  way to comparise it to the OLD ones
echo $r1 $r2 > coordinates

today=$(date +%Y%m%d)

o=00
o=$(date +%H)
m=$(date +%M)
hh=""
if (([ "$o" -ge 0 ] && [ "$o" -lt 8 ]) || ([ "$o" -ge 23 ]  && [ "$m" -ge 45 ]))
	then hh="18"
		today=$(date +%Y%m%d -d "yesterday")
elif [ "$o" -ge 8 ] && [ "$o" -lt 12 ]
	then hh="00"
elif [ "$o" -ge 12 ] && [ "$o" -lt 18 ]
	then hh="06"
elif [ "$o" -ge 18 ] || [ "$o" -lt 8 ]
	then hh="12"
fi

#today="20190115"

h=(000 003 006 009 012 015 018 021 024 027 030 033 036 039 042 045 048 051 054 057 060 063 066 069 072 075 078 081 084 087 090 093 096 099 102 105 108 111 114 117 120 123 126 129 132)

# OS VERSION - only Ubuntu/Windows
unameOut="$(uname -a)"
# case "${unameOut}" in
#     Linux*)     machine=Linux;;
#     Darwin*)    machine=Mac;;
#     CYGWIN*)    machine=Cygwin;;
#     MINGW*)     machine=MinGw;;
#     *)          machine="UNKNOWN:${unameOut}"
# esac
#echo ${machine}
if [[ $unameOut == *"Ubuntu"* || $unameOut == *"Linux"* ]]
	then
		command="wgrib2"
elif [[ $unameOut == *"Microsoft"* ]] || [[ $unameOut == *"microsoft"* ]]
	then
		command="wgrib2.exe"
fi

# curl VERSION
# for i in ${h[*]}; do curl "http://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_2_m_above_ground=on&lev_500_mb=on&lev_700_mb=on&lev_850_mb=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_mean_sea_level=on&lev_middle_cloud_layer=on&lev_surface=on&lev_tropopause=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HGT=on&var_ICEC=on&var_LFTX=on&var_PEVPR=on&var_PRATE=on&var_PRES=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&subregion=&leftlon=$lon&rightlon=$lon&toplat=$lat&bottomlat=$lat&dir=%2Fgfs.${today}${hh}" -o pro$i; done

# wget VERSION
#incipit="https://ftpprd.ncep.noaa.gov/data/nccf/com/gfs/prod/gfs."
#wget "$incipit$today/${hh}/filter_gfs_0p25_1hr.pl?file=gfs.t${hh}z.pgrb2.0p25.anl&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_2_m_above_ground=on&lev_500_mb=on&lev_700_mb=on&lev_850_mb=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_mean_sea_level=on&lev_middle_cloud_layer=on&lev_surface=on&lev_tropopause=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HGT=on&var_ICEC=on&var_LFTX=on&var_PEVPR=on&var_PRATE=on&var_PRES=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}"  2>/dev/null -O - > anlFile
wget "https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25_1hr.pl?file=gfs.t${hh}z.pgrb2.0p25.anl&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_200_mb=on&lev_2_m_above_ground=on&lev_300_mb=on&lev_400_mb=on&lev_500_mb=on&lev_600_mb=on&lev_700_mb=on&lev_850_mb=on&lev_925_mb=on&lev_950_mb=on&lev_975_mb=on&lev_mean_sea_level=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HCDC=on&var_HGT=on&var_HINDEX=on&var_ICEC=on&var_LCDC=on&var_LFTX=on&var_MCDC=on&var_PEVPR=on&var_POT=on&var_PRATE=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&var_HLCY=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_middle_cloud_layer=on&lev_tropopause=on&lev_3000-0_m_above_ground=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}%2Fatmos"  2>/dev/null -O - > anlFile
run="$(./$command anlFile | head -n 1  | cut -d'=' -f2 | cut -c9-10)"
run_date_new="$(./$command anlFile | head -n 1  | cut -d'=' -f2 | cut -d':' -f1)"
run_date_old=""
if [ -f anlFile_OLD ]; then
    run_date_old="$(./$command anlFile_OLD | head -n 1  | cut -d'=' -f2 | cut -d':' -f1)"
fi
if [ "$run_date_old" != "" ]; then
	if [ "$run_date_new" != "$run_date_old" ] || ! diff -q coordinates coordinates_OLD > /dev/null 2>&1; then # check if the run date has changed
		# echo $lat $lon
		echo "Run date has changed" # we have new data
		cp anlFile anlFile_OLD # copy the new anlFile to anlFile_OLD
	else # the run date has not changed
		# echo $lat $lon
		echo "Run date has not changed"
		exit 0 # exit the script if the run date has not changed: we already have the data
	fi
else
	cp anlFile anlFile_OLD # copy the new anlFile to anlFile_OLD
fi

#save lat and lon in coordinates_OLD file in  way to comparise it to the new ones
echo $r1 $r2 > coordinates_OLD

# main function divided into 4 in parallel
# 1° function
for i in ${h[@]:0:11};
	do
		#wget "http://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_2_m_above_ground=on&lev_500_mb=on&lev_700_mb=on&lev_850_mb=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_mean_sea_level=on&lev_middle_cloud_layer=on&lev_surface=on&lev_tropopause=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HGT=on&var_ICEC=on&var_LFTX=on&var_PEVPR=on&var_PRATE=on&var_PRES=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&subregion=&leftlon=$lon&rightlon=$lon&toplat=$lat&bottomlat=$lat&dir=%2Fgfs.${today}${hh}"  2>/dev/null -O - > pro$i
		#wget "$incipit$today/${hh}/filter_gfs_0p25_1hr.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_2_m_above_ground=on&lev_500_mb=on&lev_700_mb=on&lev_850_mb=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_mean_sea_level=on&lev_middle_cloud_layer=on&lev_surface=on&lev_tropopause=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HGT=on&var_ICEC=on&var_LFTX=on&var_PEVPR=on&var_PRATE=on&var_PRES=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}"  2>/dev/null -O - > pro$i
		wget "https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_200_mb=on&lev_2_m_above_ground=on&lev_300_mb=on&lev_400_mb=on&lev_500_mb=on&lev_600_mb=on&lev_700_mb=on&lev_850_mb=on&lev_925_mb=on&lev_950_mb=on&lev_975_mb=on&lev_mean_sea_level=on&lev_surface=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HCDC=on&var_HGT=on&var_HINDEX=on&var_ICEC=on&var_LCDC=on&var_LFTX=on&var_MCDC=on&var_PEVPR=on&var_POT=on&var_PRATE=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&var_HLCY=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_middle_cloud_layer=on&lev_tropopause=on&lev_3000-0_m_above_ground=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}%2Fatmos"  2>/dev/null -O - > pro$i
		./$command pro$i -csv csv$i.csv		# obtain infos from gribs to csvs
		cat csv$i.csv >> final.csv			# merge of csvs
done &

# 2° function
for i in ${h[@]:11:11};
	do
		wget "https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_200_mb=on&lev_2_m_above_ground=on&lev_300_mb=on&lev_400_mb=on&lev_500_mb=on&lev_600_mb=on&lev_700_mb=on&lev_850_mb=on&lev_925_mb=on&lev_950_mb=on&lev_975_mb=on&lev_mean_sea_level=on&lev_surface=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HCDC=on&var_HGT=on&var_HINDEX=on&var_ICEC=on&var_LCDC=on&var_LFTX=on&var_MCDC=on&var_PEVPR=on&var_POT=on&var_PRATE=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&var_HLCY=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_middle_cloud_layer=on&lev_tropopause=on&lev_3000-0_m_above_ground=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}%2Fatmos"  2>/dev/null -O - > pro$i
		./$command pro$i -csv csv$i.csv		# obtain infos from gribs to csvs
		cat csv$i.csv >> final.csv			# merge of csvs
done &

# 3° function
for i in ${h[@]:22:11};
	do
		wget "https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_200_mb=on&lev_2_m_above_ground=on&lev_300_mb=on&lev_400_mb=on&lev_500_mb=on&lev_600_mb=on&lev_700_mb=on&lev_850_mb=on&lev_925_mb=on&lev_950_mb=on&lev_975_mb=on&lev_mean_sea_level=on&lev_surface=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HCDC=on&var_HGT=on&var_HINDEX=on&var_ICEC=on&var_LCDC=on&var_LFTX=on&var_MCDC=on&var_PEVPR=on&var_POT=on&var_PRATE=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&var_HLCY=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_middle_cloud_layer=on&lev_tropopause=on&lev_3000-0_m_above_ground=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}%2Fatmos"  2>/dev/null -O - > pro$i
		./$command pro$i -csv csv$i.csv		# obtain infos from gribs to csvs
		cat csv$i.csv >> final.csv			# merge of csvs
done &

# 4° function
for i in ${h[@]:33:12};
	do
		wget "https://nomads.ncep.noaa.gov/cgi-bin/filter_gfs_0p25.pl?file=gfs.t${hh}z.pgrb2.0p25.f${i}&lev_0C_isotherm=on&lev_1000_mb=on&lev_10_m_above_ground=on&lev_200_mb=on&lev_2_m_above_ground=on&lev_300_mb=on&lev_400_mb=on&lev_500_mb=on&lev_600_mb=on&lev_700_mb=on&lev_850_mb=on&lev_925_mb=on&lev_950_mb=on&lev_975_mb=on&lev_mean_sea_level=on&lev_surface=on&var_ABSV=on&var_ACPCP=on&var_APCP=on&var_CAPE=on&var_CFRZR=on&var_CICEP=on&var_CIN=on&var_CPOFP=on&var_CPRAT=on&var_CRAIN=on&var_CSNOW=on&var_DPT=on&var_GUST=on&var_HCDC=on&var_HGT=on&var_HINDEX=on&var_ICEC=on&var_LCDC=on&var_LFTX=on&var_MCDC=on&var_PEVPR=on&var_POT=on&var_PRATE=on&var_PRMSL=on&var_RH=on&var_SNOD=on&var_SUNSD=on&var_TCDC=on&var_TMP=on&var_UGRD=on&var_VGRD=on&var_VIS=on&var_VVEL=on&var_VWSH=on&var_HLCY=on&lev_high_cloud_layer=on&lev_low_cloud_layer=on&lev_middle_cloud_layer=on&lev_tropopause=on&lev_3000-0_m_above_ground=on&subregion=&leftlon=$lon2&rightlon=$lon1&toplat=$lat1&bottomlat=$lat2&dir=%2Fgfs.${today}%2F${hh}%2Fatmos"  2>/dev/null -O - > pro$i
		./$command pro$i -csv csv$i.csv		# obtain infos from gribs to csvs
		cat csv$i.csv >> final.csv			# merge of csvs
done &


wait # wait until the previous functions ended

for i in ${h[*]}; do cut -d',' -f7 csv$i.csv | paste -s; done | tail -n +2 > values.csv # p 	# union of the values of all the grib files
for i in ${h[*]}; do cut -d',' -f2 csv$i.csv | head -1; done | tail -n +2 > date.csv	# p1	# obtain date $1umn

echo '"DATE"' > a.csv						# adding a comma in p2.csv temporary file
cut -d',' -f3 csv003.csv >> a.csv			# adding labels + sublabels to p2.csv: labels complete!
echo ',' > b.csv							# adding a comma in p2b.csv temporary file
cut -d',' -f4 csv003.csv >> b.csv			# atmosphere labels
paste a.csv b.csv > c.csv					# labels
#cat p2b.csv | paste -s >> p2c.csv			# labels + atmosphere labels	# p2c.csv
cat c.csv | tr ' ' '_'  | tr '\n' ',' | tr '"' ' ' | tr '\t' '-' | cut -c 4- | tr '\t'  ',' > d.csv			# transform spaces to _ (to obtain one word") p2d.csv
paste -d',' date.csv values.csv > e.csv		# adding date to datas
cat e.csv | tr '\t' ',' >> d.csv			# adding values to the header

# deleting double quotes from the date >> deleting the last part of the time format ":00" and spaces before and after comma
cat d.csv | tr '"' ' ' | sed -i -e 's/, /,/g;s/ ,/,/g;s/:00:00/:00/g' d.csv 

# adding a comma and a progressive number at the end of each line and substitute ',,' with ',' where found 
sed 's/$/,/' d.csv | awk '{if (NR>=1&&NR<46) print $0, NR }' | sed 's/,,/,/g' > final.csv

# awk '{if (NR>=2&&NR<46) print $0, NR }' d.csv > final.csv	# added count numbers as last column

# transforming the final.csv into an html file
echo -e "<html><body><table style='font-family:"Arial", Courier, monospace; font-size:60%; white-space:nowrap; overflow: hidden; border-collapse: collapse;' border='1'>" > final.html
    while read INPUT ; do
            echo "<tr><td>${INPUT//,/</td><td>}</td></tr>" >> final.html;
    done < final.csv ;
echo -e "</font></table></body></html>" >> final.html

# cleaning of some files
# if [ -e "final.csv" ]; then rm final.csv; fi	# remove final.csv
for i in ${h[*]};								# remove all pro*.csv and csv*.csv files
	do
		[ -e "pro$i" ] && rm pro$i && echo "pro$i removed"
		[ -e "csv$i.csv" ] && rm csv$i.csv && echo "csv$i.csv removed"
done

tail -n +2 final.csv > data.csv	# obtaining data.csv containing only data without the first line (head)

# check if the imageFiles folder already exists
if [ -d graphs ]   
then
    echo "..creating graphs folder"
else
    mkdir -p graphs
fi

# check if the save folder already exists
if [ -d save ]   
then
    echo "..creating save folder"
else
    mkdir -p save
fi

plot_scripts=(
    pressureWind.gp
    precipitations.gp
    clouds.gp
    hgt.gp
    temperatures.gp
    cape-lftx.gp
    precTypes.gp
    health.gp
    mist.gp
    stability.gp
    kindex.gp
    weather.gp
)

for script in "${plot_scripts[@]}"; do
    out="graphs/${script%.*}.png"
    gnuplot -e "run=$run;lat=$r1;lon=$r2" "./$script" > "$out"
done

convert \( graphs/weather.png graphs/health.png graphs/pressureWind.png  -append \) \( graphs/temperatures.png graphs/hgt.png graphs/precTypes.png -append \) \( graphs/cape-lftx.png graphs/kindex.png graphs/precipitations.png -append \) \( graphs/stability.png graphs/clouds.png -append \) +append graphs/weatherForecastFinal.png

# save the final weather forecast image and data with lat, lon, date and run in the save folder
ts=$(date +%d%m%Y)
[[ ! -f "save/weatherForecast_${r1}#${r2}_${ts}-${run}z.png" ]] && cp graphs/weatherForecastFinal.png "save/weatherForecast_${r1}#${r2}_${ts}-${run}z.png"
[[ ! -f "save/final_forecasting_snow_${r1}#${r2}_${ts}-${run}z.xlsx" ]] && cp data/final_forecasting_snow.xlsx "save/final_forecasting_snow_${r1}#${r2}_${ts}-${run}z.xlsx"


# not simple weather
python3 convertXLSX.py
python3 saveFile.py
python3 my.py

# simple weather
python3 saveSimpleFile.py
python3 mySimple.py

# delete previous pdf, png and xlsx versions
if [ -f simpleWeatherSimply.pdf ] 
then
	rm simpleWeatherSimply.pdf 
fi

if [ -f simpleWeatherSimply.png ]
then
	rm simpleWeatherSimply.png
fi

# TO Review: Revise the conversion of simpleWeatherSimply.xlsx to pdf and png
# above all the libreoffice7.2 is installed
# convert simpleWeatherSimply.xlsx to pdf\
# alternative way --> unoconv simpleWeatherSimply.xlsx
# alternative way --> soffice --headless --convert-to pdf simpleWeatherSimply.xlsx
if [ -f /usr/local/bin/libreoffice7.2 ]
then
	libreoffice7.2 --headless --convert-to pdf:calc_pdf_Export --outdir . simpleWeatherSimply.xlsx
	# convert simpleWeatherSimply.pdf to png
	gs -sDEVICE=pngalpha -o simpleWeatherSimply.png -r144 simpleWeatherSimply.pdf
fi

# check if the data folder already exists
if [ -d data ]   
then
    echo "..creating data folder"
else
    mkdir -p data
fi
# move data files in data folder
mv -t data final.xlsx simpleWeather.xlsx simpleWeatherSimply.xlsx

# copy final.csv in the data folder
cp final.csv data	
# check if python3 is installed and if so execute the forecasting.py script
type -P python3 >/dev/null 2>&1 && python3 forecasting.py

