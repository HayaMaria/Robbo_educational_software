#!/bin/bash
# this script install repitierhost x64 and all copy all setting for Robbo3dmini
user_home=`xdg-user-dir`
user_desktop=`xdg-user-dir DESKTOP`
user=$SUDO_USER
current_dir=`pwd`

if [[ "$USER" == "root" ]]
then
	echo "Ok, starting";
else
	echo "Please, start this script with sudo: sudo ./2.sh";
	exit;
fi


if [ "/$SUDO_USER" != "/root" ]
then
	if [ "/$SUDO_USER" != "/" ]
	then
		user_home=/home/$SUDO_USER
        user_desktop="${user_home}/Рабочий стол"
	else
		user="root"
	fi
fi



echo $SUDO_USER
echo $user
echo $user_home
echo $user_desktop


# delete old repitierhost install
# echo "please enter your user password and press enter"
# echo "пожалуйста введите свой пароль и нажмите enter"

# delete old mono settings
sudo rm -rf $user_home/.mono
# delete old Slic3r settings
sudo rm -rf $user_home/.Slic3r
# delete old repitierhost settings
sudo rm -rf $user_home/.Slic3rPE

sudo rm -rf /opt/RepetierHost

sudo rm -f "$user_desktop/repetier-RepetierHost.desktop"

[ -f repetierhost.tar.gz ] || { echo "ERROR: repetierhost.tar.gz not found"; exit 1; }
sudo tar -xvf repetierhost.tar.gz -C /opt

cd $current_dir
sudo rm -rf ~/.local/share/RepetierHost/

sudo apt-get -qqy install mono-complete
sudo apt-get -qqy install freeglut3

cd /opt/RepetierHost || { echo "ERROR: /opt/RepetierHost not found"; exit 1; }
sudo bash ./configureFirst.sh

# add user to dialout group to grant sccess to serial ports
sudo usermod "$user" -aG dialout
sudo usermod root -aG dialout

sudo rm -rf /opt/RepetierHost/plugins/CuraEngine
sudo mv ./repetier-RepetierHost.desktop "$user_desktop"

cd $current_dir

[ -f repetierhost.dotfiles.slic3rpe.tar.gz ] || { echo "ERROR: repetierhost.dotfiles.slic3rpe.tar.gz not found"; exit 1; }
sudo tar -xvf repetierhost.dotfiles.slic3rpe.tar.gz -C $user_home
echo "extracted repetierhost.dotfiles.slic3rpe.tar.gz to $user_home-------------------------------------------------------------------"
[ -f repetierhost.dotfiles.slic3r.tar.gz ] || { echo "ERROR: repetierhost.dotfiles.slic3r.tar.gz not found"; exit 1; }
sudo tar -xvf repetierhost.dotfiles.slic3r.tar.gz -C $user_home
echo "extracted repetierhost.dotfiles.slic3r.tar.gz to $user_home-------------------------------------------------------------------"
[ -f repetierhost.dotfiles.mono.tar.gz ] || { echo "ERROR: repetierhost.dotfiles.mono.tar.gz not found"; exit 1; }
sudo tar -xvf repetierhost.dotfiles.mono.tar.gz -C $user_home
echo "extracted repetierhost.dotfiles.mono.tar.gz to $user_home-------------------------------------------------------------------"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.Slic3r" && sudo chmod -R 755 "$user_home/.Slic3r"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.Slic3rPE" && sudo chmod -R 755 "$user_home/.Slic3rPE"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.mono" && sudo chmod -R 755 "$user_home/.mono"
echo "rights on .mono and .SlicerSlic3r and .SlicerSlic3rPE are 777-------------------------------------------------------------------"

find "$user_home/.Slic3r" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;
find "$user_home/.Slic3rPE" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;
find "$user_home/.mono" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;

cd $current_dir

#copy PrusaSlicer and config for Protos
#cp -r ./PrusaSlicer ~/
#sudo chmod -R 777 $user_home/PrusaSlicer

##копируем конфигбандлы в домашнюю директорию, чтобы в случае проблем с .slic3r и .slic3rpe можно было загрузить пресеты из бандлов
#copy settings for Protos
sudo cp -r PrusaSlicer_config_bundle ~/
sudo chmod 777 ~/PrusaSlicer_config_bundle

#copy settings for ROBBO MINI
sudo cp -r Slic3r_config_bundle ~/
sudo chmod 777 ~/Slic3r_config_bundle

[ -f slic3r-1.3.0-linux-x64.tar.bz2 ] || { echo "ERROR: slic3r-1.3.0-linux-x64.tar.bz2 not found"; exit 1; }
sudo tar -xvf slic3r-1.3.0-linux-x64.tar.bz2 -C /opt/RepetierHost/
[ -f PrusaSlicer-2.0.0+linux64-201905201652.tar.bz2 ] || { echo "ERROR: PrusaSlicer-2.0.0+linux64-201905201652.tar.bz2 not found"; exit 1; }
sudo tar -xvf PrusaSlicer-2.0.0+linux64-201905201652.tar.bz2 -C /opt/RepetierHost/
sudo chmod -R 755 "/opt/RepetierHost"

sudo mkdir -p ~/.local/share/RepetierHost/
[ -f Slic3r_local.tar.gz ] || { echo "ERROR: Slic3r_local.tar.gz not found"; exit 1; }
sudo tar -xvf Slic3r_local.tar.gz -C ~/.local/share/RepetierHost/
sudo chmod -R 755 ~/.local/share/RepetierHost/

#для установки рабочего конфига .mono ставим пакет xmlstarlet, чтобы отредактировать xml таблицу в папке .mono
sudo apt install xmlstarlet

new_dir="$user_home/.local/share/RepetierHost"
cd "$user_home/.mono/registry/CurrentUser/software/repetier" || { echo "ERROR: directory not found"; exit 1; }
sudo xmlstarlet ed --inplace -u "/values/value[5]" -v "$new_dir" values.xml || echo "WARNING: xmlstarlet update failed, check values.xml structure"

cd $current_dir
[ -f "$current_dir/Printer_Settings.tar.gz" ] || { echo "ERROR: Printer_Settings.tar.gz not found"; exit 1; }
tar -xvf "$current_dir/Printer_Settings.tar.gz" -C "$user_desktop"

chmod 644 "$user_desktop/repetier-RepetierHost.desktop"
chmod 644 "$user_desktop/Printer Settings"

echo "CONGRATULATIONS!!! FINISHED!!!"
