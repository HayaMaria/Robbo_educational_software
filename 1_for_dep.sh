#!/bin/bash
echo "This script installs ALL ROBBO Software for ROBBO educational hardware (Roboplatform, Lab, 3D-printer,etc and some extra applications to teach children programming, robotics, 3d-modeling, etc"
user_home=`xdg-user-dir`
current_dir=`pwd`
user_desktop=`xdg-user-dir DESKTOP`
# homedir=$( getent passwd "$SUDO_USER" | cut -d: -f6 );

echo "$user_home ; $current_dir ; $user_desktop ; $homedir ; $HOME";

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
        if  ! [ -f ${XDG_CONFIG_HOME:-$user_home/.config}/user-dirs.dirs ]
        then
            echo "Manually detecting  user_home and user_desktop because these vars can't be auto detected in sudo mode"
            user_home=/home/$SUDO_USER
            user_desktop="${user_home}/Рабочий стол"
        fi
    fi
fi

echo $user_desktop

# exit;

sudo apt-get update
# delete old arduino
#echo "please enter your user password and press enter"
#echo "пожалуйста введите свой пароль и нажмите enter"
# remove repo arduino
sudo apt-get remove arduino
echo "Old arduino was removed-------------------------------------------------------------------"
# exit;

# add user to dialout group to grant sccess to serial ports
sudo usermod "$SUDO_USER" -aG dialout
sudo usermod root -aG dialout
echo "added root and user to dialout-------------------------------------------------------------------"
# exit;

# install all packages robboscratch needs to
cd "$current_dir"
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

#wget http://security.ubuntu.com/ubuntu/pool/universe/libg/libgksu/libgksu2-0_2.0.13~pre1-9ubuntu2_amd64.deb
#wget http://security.ubuntu.com/ubuntu/pool/universe/g/gksu/gksu_2.0.2-9ubuntu1_amd64.deb
# sudo apt-get -qqy install ./libgksu2-0_2.0.13~pre1-9ubuntu2_amd64.deb
# sudo apt-get -qqy install ./gksu_2.0.2-9ubuntu1_amd64.deb
# echo "installed libgksu2... gksu_2.0.2...-------------------------------------------------------------------"
# # exit;

# robbo soft install
echo "installing RobboScratch3-------------------------------------------------------------------"
[ -f ./robboscratch3-3.50.0-2.x86_64.deb ] || { echo "ERROR: robboscratch3-3.50.0-2.x86_64.deb not found"; exit 1; }
sudo apt-get -y install ./robboscratch3-3.50.0-2.x86_64.deb
#sudo apt-get -y install ./robbojunior0.0.15-x64.deb
echo "installed RobboScratch3-------------------------------------------------------------------"
# exit;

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
[ -f gcodetools_Inkscape_v0-92-2.tar.gz ] || { echo "ERROR: gcodetools_Inkscape_v0-92-2.tar.gz not found"; exit 1; }
sudo tar -xvf gcodetools_Inkscape_v0-92-2.tar.gz -C /usr/share/inkscape/extensions
#exit;

#install KiCad

echo "installing kicad-------------------------------------------------------------------"

sudo apt-get -qqy  install kicad

echo "installed kicad-------------------------------------------------------------------"
##Install Arduino IDE 1.0.5 /// processing /// gcompris

#uninstall different
#cd /opt/arduino-1.6.10/
#./uninstall.sh
#
cd "$current_dir"
[ -f RRR1.tar.gz ] || { echo "ERROR: RRR1.tar.gz not found"; exit 1; }
sudo tar -xvf RRR1.tar.gz -C /opt
echo "extracted RRR1.tar.gz to /opt -------------------------------------------------------------------"
cd /opt/processing-3.5.4/ || { echo "ERROR: /opt/processing-3.5.4/ not found"; exit 1; }
echo "installing processing-3.5.4-------------------------------------------------------------------"
sudo ./install.sh
cd /opt/arduino-1.0.5/ || { echo "ERROR: /opt/arduino-1.0.5/ not found"; exit 1; }
echo "installing arduino -------------------------------------------------------------------"
sudo ./install.sh

cd "$current_dir"
cp -f "$current_dir/arduino-arduinoide105.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/arduino-arduinoide105.desktop" && sudo chmod 644 "$user_desktop/arduino-arduinoide105.desktop"
sudo cp -f "$current_dir/arduino-arduinoide105.desktop" /usr/share/applications/


cd "$current_dir"
[ -f arduino-1.8.19-linux64.tar.xz ] || { echo "ERROR: arduino-1.8.19-linux64.tar.xz not found"; exit 1; }
sudo tar -xvf arduino-1.8.19-linux64.tar.xz -C /opt
cd /opt/arduino-1.8.19/ || { echo "ERROR: /opt/arduino-1.8.19/ not found"; exit 1; }
sudo ./install.sh
sudo ./arduino-linux-setup.sh "$SUDO_USER"

#cd "$current_dir"
#sudo tar -xvf RRR1.tar.gz -C /opt

cp -f "$current_dir/gcompris.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/gcompris.desktop" && sudo chmod 644 "$user_desktop/gcompris.desktop"
sudo cp -f "$current_dir/gcompris.desktop" /usr/share/applications/

cp -f "$current_dir/arduino-arduinoide.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/arduino-arduinoide.desktop" && sudo chmod 644 "$user_desktop/arduino-arduinoide.desktop"
sudo cp -f "$current_dir/arduino-arduinoide.desktop" /usr/share/applications/

cp -f "$current_dir/processing-pde.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/processing-pde.desktop" && sudo chmod 644 "$user_desktop/processing-pde.desktop"
sudo cp -f "$current_dir/processing-pde.desktop" /usr/share/applications

cp -f "$current_dir/freecad.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/freecad.desktop" && sudo chmod 644 "$user_desktop/freecad.desktop"
sudo cp -f "$current_dir/freecad.desktop" /usr/share/applications/

cp -f "$current_dir/inkscape.desktop" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/inkscape.desktop" && sudo chmod 644 "$user_desktop/inkscape.desktop"
sudo cp -f "$current_dir/inkscape.desktop" /usr/share/applications/

# copy dir with Ardunio sketch to be uploaded with Scratch4arduino
#cp -rf "$current_dir/Arduino" "$user_desktop/Arduino_S4A"
#echo "cp -rf \"$current_dir/Arduino\" \"$user_desktop/Arduino_S4A\"-------------------------------------------------------------------"

# Install Ardublock plugin to Arduino 1.0.5

sudo mkdir -p /opt/arduino-1.0.5/tools/ArduBlockTool/tool
sudo cp -f "$current_dir/ardublock-russian-20130810.jar" /opt/arduino-1.0.5/tools/ArduBlockTool/tool
echo "ardublock-russian-20130810.jar-------------------------------------------------------------------"

#install unity hub
sudo cp -f "$current_dir/UnityHub.AppImage" "$user_desktop"
sudo chown "$SUDO_USER:$SUDO_USER" "$user_desktop/UnityHub.AppImage" && sudo chmod 755 "$user_desktop/UnityHub.AppImage"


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
cd "$current_dir"
if [ -f ./2.sh ]; then
    ./2.sh
else
    echo "ERROR: 2.sh not found in $current_dir"
    exit 1
fi
