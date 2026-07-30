#!/bin/bash
echo "This script installs ALL ROBBO Software for ROBBO educational hardware (Roboplatform, Lab, 3D-printer,etc and some extra applications to teach children programming, robotics, 3d-modeling, etc"
user_home=`xdg-user-dir`
current_dir=`pwd`
user_desktop=`xdg-user-dir DESKTOP`
# homedir=$( getent passwd "$SUDO_USER" | cut -d: -f6 );

# Подключаем файл с переменными, содержащими имена файлов компонентов
source "$current_dir/components.sh"

echo "$user_home ; $current_dir ; $user_desktop ; $HOME";

if [[ "$USER" == "root" ]]
then
	echo "Ok, starting";
else
	echo "Please, start this script with sudo: sudo ./1.sh";
	exit;
fi

ping -w 3 8.8.8.8
if [[ $? -ne 0 ]]
then
	echo "No internet connection!!!";
	exit;
fi

# Initialize shared install log (one log for both 1.sh and 2.sh)
LOG_FILE="$current_dir/install.log"
echo "=== ROBBO Software Installation Log ===" > "$LOG_FILE"
echo "Started at: $(date)" >> "$LOG_FILE"
echo "Script: $0" >> "$LOG_FILE"
echo "User: $SUDO_USER" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
# Redirect all output to both console and log file
exec > >(tee -a "$LOG_FILE") 2>&1

if [ "/$SUDO_USER" != "/root" ]
then
	if [ "/$SUDO_USER" != "/" ]
	then
        user_home=/home/$SUDO_USER
        # Пытаемся определить рабочий стол через xdg-user-dir, запуская от имени пользователя
        user_desktop=$(sudo -u "$SUDO_USER" xdg-user-dir DESKTOP 2>/dev/null)
        if [ -z "$user_desktop" ] || [ ! -d "$user_desktop" ]; then
            if [ -f "${XDG_CONFIG_HOME:-$user_home/.config}/user-dirs.dirs" ]; then
                source "${XDG_CONFIG_HOME:-$user_home/.config}/user-dirs.dirs"
                user_desktop="${XDG_DESKTOP_DIR:-$user_home/Desktop}"
            else
                echo "Manually detecting user_desktop because xdg-user-dir failed"
                # Пробуем разные варианты названия папки рабочего стола
                for dir in "Рабочий стол" "Desktop" "桌面" "Escritorio" "Bureau"; do
                    if [ -d "$user_home/$dir" ]; then
                        user_desktop="$user_home/$dir"
                        break
                    fi
                done
                # Если ничего не нашли, используем Desktop
                if [ -z "$user_desktop" ]; then
                    user_desktop="$user_home/Desktop"
                fi
            fi
        fi
        echo "Detected user_desktop: $user_desktop"
    fi
fi

echo "$user_desktop"

# exit;

sudo apt-get update
# delete old arduino
#echo "please enter your user password and press enter"
#echo "пожалуйста введите свой пароль и нажмите enter"
# remove repo arduino
sudo apt-get -y remove arduino
echo "Old arduino was removed-------------------------------------------------------------------"
# exit;

# add user to dialout group to grant sccess to serial ports
sudo usermod "$SUDO_USER" -aG dialout
sudo usermod root -aG dialout
echo "added root and user to dialout-------------------------------------------------------------------"
# exit;

# install all packages robboscratch needs to
cd "$current_dir" || exit
# sudo dpkg --add-architecture i386
# echo "add architecture i386-------------------------------------------------------------------"
# sudo apt-get -qqy update
# sudo apt-get -qqy install libgtk2.0-0:i386  libnss3:i386  libssl1.0.0:i386  libasound2:i386  libc6:i386 libgif7:i386  libjpeg8:i386 libpulse0:i386  libx11-6:i386  libxext6:i386  libxi6:i386  libxrender1:i386  libxtst6:i386  libxt6:i386  libasound2-plugins:i386
 sudo apt-get -y install menu avrdude
echo "installed menu avrdude -------------------------------------------------------------------"
# exit;

# bluman is thru for serial bluetooth
sudo apt-get -y install blueman >/dev/null
#sudo apt-get -y purge gnome-bluetooth
echo "installed blueman-------------------------------------------------------------------"
# exit;


# fix Ubuntu 18 and Mint 18 libcurl 3 and 4 bug https://bugs.launchpad.net/ubuntu/+source/curl/+bug/1754294
# don't need this since mint 19.2
#sudo apt-get -qqy remove libcurl3:i386 libcurl3 libcurl4:i386 libcurl4
#sudo add-apt-repository -y ppa:xapienz/curl34
#sudo apt-get -qqy update
#sudo apt-get -qqy install libcurl4:i386 libcurl3
#sudo apt-get -qqy install libcurl4  libcurl3

##remove bellow
#sudo apt-get -qqy remove libcurl3:i386 libcurl3 libcurl4:i386 libcurl4
#sudo add-apt-repository -y --remove ppa:xapienz/curl34
#sudo apt-get -qqy update
#sudo apt-get -qqy install libcurl3:i386


#wget http://security.ubuntu.com/ubuntu/pool/main/libp/libpng/libpng12-0_1.2.54-1ubuntu1.1_i386.deb
#wget http://security.ubuntu.com/ubuntu/pool/main/libp/libpng/libpng12-0_1.2.54-1ubuntu1.1_amd64.deb
# sudo apt-get -qqy install ./libpng12-0_1.2.54-1ubuntu1.1_i386.deb
# sudo apt-get -qqy install ./libpng12-0_1.2.54-1ubuntu1.1_amd64.deb
# echo "installed libpng12-0_1.2.54*-------------------------------------------------------------------"
# # exit;

# install pkexec (replacement for gksu)
sudo apt-get -y install policykit-1
echo "installed pkexec (policykit-1)-------------------------------------------------------------------"

# robbo soft install
echo "installing RobboScratch3-------------------------------------------------------------------"
[ -f ./"$ROBBO_SCRATCH_3" ] || { echo "ERROR: $ROBBO_SCRATCH_3 not found"; exit 1; }
sudo apt-get -y install ./"$ROBBO_SCRATCH_3"
echo "installed RobboScratch3-------------------------------------------------------------------"
# exit;

# robbo junior install
echo "installing RobboJunior-------------------------------------------------------------------"
if [ -f ./"$ROBBO_JUNIOR" ]; then
    sudo apt-get -y install ./"$ROBBO_JUNIOR" && echo "installed RobboJunior-------------------------------------------------------------------" || echo "WARNING: RobboJunior installation failed (see error above), continuing..."
else
    echo "ERROR: $ROBBO_JUNIOR not found, skipping RobboJunior"
fi
echo "--- RobboJunior section end ---"

## Scratch for Arduino s4a
#sudo apt-get -qqy install ./S4A16.deb
#echo "installed S4A16.deb-------------------------------------------------------------------"
#cp -f "$current_dir/s4a.desktop" "$user_desktop"
#chmod 777 $user_desktop/s4a.desktop
#echo "chmod 777 $user_desktop/s4a.desktop-------------------------------------------------------------------"
## exit;

#freecad
echo "installing freecad-------------------------------------------------------------------"
add-apt-repository -y ppa:freecad-maintainers/freecad-stable
sudo apt-get -y update
sudo apt-get -y install freecad
echo "installed freecad-------------------------------------------------------------------"
# exit;

#inkscape
echo "installing inkscape-------------------------------------------------------------------"
add-apt-repository -y ppa:inkscape.dev/stable
sudo apt-get -qqy update
sudo apt-get -qqy install inkscape
echo "installed inkscape-------------------------------------------------------------------"
# exit;

#install gcodetools
echo "installing gcodetools-------------------------------------------------------------------"
sudo apt-get -qqy install python3-lxml
sudo apt-get -qqy install python3-pip
sudo pip install numpy
[ -f "$GCODETOOLS_INKSCAPE" ] || { echo "ERROR: $GCODETOOLS_INKSCAPE not found"; exit 1; }
sudo unzip -o "$GCODETOOLS_INKSCAPE" -d /usr/share/inkscape/extensions
#exit;

#install KiCad

echo "installing kicad-------------------------------------------------------------------"
sudo apt-get -qqy install kicad && echo "installed kicad-------------------------------------------------------------------" || echo "WARNING: KiCad installation failed (see error above), continuing..."
echo "--- KiCad section end ---"
##Install Arduino IDE 1.0.5 /// processing /// gcompris

#uninstall different
#cd /opt/arduino-1.6.10/
#./uninstall.sh
#
cd "$current_dir" || exit
[ -f "$RRR1" ] || { echo "ERROR: $RRR1 not found"; exit 1; }
sudo tar -xvf "$RRR1" -C /opt
echo "extracted $RRR1 to /opt -------------------------------------------------------------------"
cd /opt/processing-3.5.4/ || { echo "ERROR: /opt/processing-3.5.4/ not found"; exit 1; }
echo "installing processing-3.5.4-------------------------------------------------------------------"
sudo ./install.sh
cd /opt/arduino-1.0.5/ || { echo "ERROR: /opt/arduino-1.0.5/ not found"; exit 1; }
echo "installing arduino -------------------------------------------------------------------"
sudo ./install.sh

cd "$current_dir" || exit
cp -f "$current_dir/$ARDUINO_ARDUINOIDE105_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$ARDUINO_ARDUINOIDE105_DESKTOP" && sudo chmod 644 "$user_desktop/$ARDUINO_ARDUINOIDE105_DESKTOP"
sudo cp -f "$current_dir/$ARDUINO_ARDUINOIDE105_DESKTOP" /usr/share/applications/


cd "$current_dir" || exit
[ -f "$ARDUINO" ] || { echo "ERROR: $ARDUINO not found"; exit 1; }
sudo unzip -o "$ARDUINO" -d /opt
# определяем имя распакованной папки для запуска установки
ARDUINO_DIR=$(find /opt -maxdepth 1 -name "arduino*" -type d | head -1)
if [ -z "$ARDUINO_DIR" ]; then
    echo "ERROR: could not find Arduino directory in /opt after extracting $ARDUINO"
    exit 1
fi
echo "Arduino extracted to: $ARDUINO_DIR"
cd "$ARDUINO_DIR" || { echo "ERROR: $ARDUINO_DIR not found"; exit 1; }
sudo ./install.sh
sudo ./arduino-linux-setup.sh "$SUDO_USER"

#cd "$current_dir"
#sudo tar -xvf RRR1.tar.gz -C /opt

cd "$current_dir" || exit
[ -f "$GCOMPRIS_QT" ] || { echo "ERROR: $GCOMPRIS_QT not found"; exit 1; }
# Автоматический режим установки GCompris: принимаем лицензию и используем путь по умолчанию
echo -e "y\n" | sudo bash ./"$GCOMPRIS_QT" --auto 2>/dev/null || echo -e "y\nY\n" | sudo bash ./"$GCOMPRIS_QT" 2>/dev/null || echo "WARNING: GCompris installation may have had issues, continuing..."
echo "installed GCompris-------------------------------------------------------------------"
cp -f "$current_dir/$GCOMPRIS_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$GCOMPRIS_DESKTOP" && sudo chmod 644 "$user_desktop/$GCOMPRIS_DESKTOP"
sudo cp -f "$current_dir/$GCOMPRIS_DESKTOP" /usr/share/applications/

cp -f "$current_dir/$ARDUINO_ARDUINOIDE_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$ARDUINO_ARDUINOIDE_DESKTOP" && sudo chmod 644 "$user_desktop/$ARDUINO_ARDUINOIDE_DESKTOP"
sudo cp -f "$current_dir/$ARDUINO_ARDUINOIDE_DESKTOP" /usr/share/applications/

cp -f "$current_dir/$PROCESSING_PDE_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$PROCESSING_PDE_DESKTOP" && sudo chmod 644 "$user_desktop/$PROCESSING_PDE_DESKTOP"
sudo cp -f "$current_dir/$PROCESSING_PDE_DESKTOP" /usr/share/applications

cp -f "$current_dir/$FREECAD_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$FREECAD_DESKTOP" && sudo chmod 644 "$user_desktop/$FREECAD_DESKTOP"
sudo cp -f "$current_dir/$FREECAD_DESKTOP" /usr/share/applications/

cp -f "$current_dir/$INKSCAPE_DESKTOP" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/$INKSCAPE_DESKTOP" && sudo chmod 644 "$user_desktop/$INKSCAPE_DESKTOP"
sudo cp -f "$current_dir/$INKSCAPE_DESKTOP" /usr/share/applications/

# copy dir with Ardunio sketch to be uploaded with Scratch4arduino
#cp -rf "$current_dir/Arduino" "$user_desktop/Arduino_S4A"
#echo "cp -rf \"$current_dir/Arduino\" \"$user_desktop/Arduino_S4A\"-------------------------------------------------------------------"

# Install Ardublock plugin to Arduino 1.0.5

sudo mkdir -p /opt/arduino-1.0.5/tools/ArduBlockTool/tool
sudo unzip -o "$current_dir/$ARDUBLOCK" -d /opt/arduino-1.0.5/tools/ArduBlockTool/tool
echo "$ARDUBLOCK-------------------------------------------------------------------"

## fix
sudo apt-get install -qqyf

##unity (for the future)
#sudo apt-get -qqy install mono-reference-assemblies-3.5
#sudo apt-get -qqy install -f
#sudo apt-get -qqy install ./unity-editor_amd64.deb
## external mono develop
#sudo apt-get -qqy install flatpak
#flatpak -y install --user --from https://download.mono-project.com/repo/monodevelop.flatpakref


echo "переходим на установку Repetierhost для Robbo 3D mini"
export LOG_FILE
cd "$current_dir" || exit
if [ -f ./install_repetierhost_for_robbo3dmini.sh ]; then
    ./install_repetierhost_for_robbo3dmini.sh
else
    echo "ERROR: install_repetierhost_for_robbo3dmini.sh not found in $current_dir"
    exit 1
fi
