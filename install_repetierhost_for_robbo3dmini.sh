#!/bin/bash
# this script install repitierhost x64 and all copy all setting for Robbo3dmini
user_home=`xdg-user-dir`
user_desktop=`xdg-user-dir DESKTOP`
user=$SUDO_USER
current_dir=`pwd`

# Подключаем файл с переменными, содержащими имена файлов компонентов
source "$current_dir/components.sh"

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



echo "$SUDO_USER"
echo "$user"
echo "$user_home"
echo "$user_desktop"


# delete old repitierhost install
# echo "please enter your user password and press enter"
# echo "пожалуйста введите свой пароль и нажмите enter"

# delete old mono settings
sudo rm -rf "$user_home/.mono"
# delete old Slic3r settings
sudo rm -rf "$user_home/.Slic3r"
# delete old repitierhost settings
sudo rm -rf "$user_home/.Slic3rPE"

sudo rm -rf /opt/RepetierHost

sudo rm -f "$user_desktop/$REPETIER_REPETIERHOST_DESKTOP"

[ -f "$REPETIER_HOST_LINUX" ] || { echo "ERROR: $REPETIER_HOST_LINUX not found"; exit 1; }
sudo tar -xvf "$REPETIER_HOST_LINUX" -C /opt

cd "$current_dir" || exit
sudo rm -rf "$user_home/.local/share/RepetierHost/"

sudo apt-get -qqy install mono-complete
sudo apt-get -qqy install freeglut3

cd /opt/RepetierHost || { echo "ERROR: /opt/RepetierHost not found"; exit 1; }
sudo bash ./configureFirst.sh

# add user to dialout group to grant sccess to serial ports
sudo usermod "$user" -aG dialout
sudo usermod root -aG dialout

sudo rm -rf /opt/RepetierHost/plugins/CuraEngine
sudo mv ./"$REPETIER_REPETIERHOST_DESKTOP" "$user_desktop"

cd "$current_dir" || exit

[ -f "$REPETIERHOST_DOTFILES_SLIC3RPE" ] || { echo "ERROR: $REPETIERHOST_DOTFILES_SLIC3RPE not found"; exit 1; }
sudo tar -xvf "$REPETIERHOST_DOTFILES_SLIC3RPE" -C "$user_home"
echo "extracted $REPETIERHOST_DOTFILES_SLIC3RPE to $user_home-------------------------------------------------------------------"
[ -f "$REPETIERHOST_DOTFILES_SLIC3R" ] || { echo "ERROR: $REPETIERHOST_DOTFILES_SLIC3R not found"; exit 1; }
sudo tar -xvf "$REPETIERHOST_DOTFILES_SLIC3R" -C "$user_home"
echo "extracted $REPETIERHOST_DOTFILES_SLIC3R to $user_home-------------------------------------------------------------------"
[ -f "$REPETIERHOST_DOTFILES_MONO" ] || { echo "ERROR: $REPETIERHOST_DOTFILES_MONO not found"; exit 1; }
sudo tar -xvf "$REPETIERHOST_DOTFILES_MONO" -C "$user_home"
echo "extracted $REPETIERHOST_DOTFILES_MONO to $user_home-------------------------------------------------------------------"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.Slic3r" && sudo chmod -R 755 "$user_home/.Slic3r"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.Slic3rPE" && sudo chmod -R 755 "$user_home/.Slic3rPE"
sudo chown -R "$SUDO_USER:$SUDO_USER" "$user_home/.mono" && sudo chmod -R 755 "$user_home/.mono"
echo "rights on .mono and .SlicerSlic3r and .SlicerSlic3rPE are 777-------------------------------------------------------------------"

find "$user_home/.Slic3r" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;
find "$user_home/.Slic3rPE" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;
find "$user_home/.mono" -type f -exec sed -i -r 's/robboclub/'"$SUDO_USER"'/g' {} \;

cd "$current_dir" || exit

#copy PrusaSlicer and config for Protos
#cp -r ./PrusaSlicer ~/
#sudo chmod -R 777 $user_home/PrusaSlicer

##копируем конфигбандлы в домашнюю директорию, чтобы в случае проблем с .slic3r и .slic3rpe можно было загрузить пресеты из бандлов
#copy settings for Protos
sudo cp -r "$PRUSA_SLICER_CONFIG_BUNDLE" "$user_home/"
sudo chmod 777 "$user_home/$PRUSA_SLICER_CONFIG_BUNDLE"

#copy settings for ROBBO MINI
sudo cp -r "$SLIC3R_CONFIG_BUNDLE" "$user_home/"
sudo chmod 777 "$user_home/$SLIC3R_CONFIG_BUNDLE"

[ -f "$SLIC3R" ] || { echo "ERROR: $SLIC3R not found"; exit 1; }
sudo unzip -o "$SLIC3R" -d /opt/RepetierHost/
[ -f "$PRUSA_SLICE" ] || { echo "ERROR: $PRUSA_SLICE not found"; exit 1; }
sudo cp "$PRUSA_SLICE" /opt/RepetierHost/
sudo chmod +x /opt/RepetierHost/"$PRUSA_SLICE"
sudo chmod -R 755 "/opt/RepetierHost"

sudo mkdir -p "$user_home/.local/share/RepetierHost/"
[ -f "$SLIC3R_LOCAL" ] || { echo "ERROR: $SLIC3R_LOCAL not found"; exit 1; }
sudo tar -xvf "$SLIC3R_LOCAL" -C "$user_home/.local/share/RepetierHost/"
sudo chmod -R 755 "$user_home/.local/share/RepetierHost/"

#для установки рабочего конфига .mono ставим пакет xmlstarlet, чтобы отредактировать xml таблицу в папке .mono
sudo apt install xmlstarlet

new_dir="$user_home/.local/share/RepetierHost"
cd "$user_home/.mono/registry/CurrentUser/software/repetier" || { echo "ERROR: directory not found"; exit 1; }
sudo xmlstarlet ed --inplace -u "/values/value[5]" -v "$new_dir" values.xml || echo "WARNING: xmlstarlet update failed, check values.xml structure"

cd "$current_dir" || exit
[ -f "$current_dir/$PRINTER_SETTINGS" ] || { echo "ERROR: $PRINTER_SETTINGS not found"; exit 1; }
tar -xvf "$current_dir/$PRINTER_SETTINGS" -C "$user_desktop"

chmod 644 "$user_desktop/$REPETIER_REPETIERHOST_DESKTOP"
chmod 644 "$user_desktop/Printer Settings"

echo "CONGRATULATIONS!!! FINISHED!!!"
