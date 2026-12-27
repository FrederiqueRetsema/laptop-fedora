function firewall_settings_chromecast() {
	firewall-cmd --zone=home --change-interface=wlp2s0
	firewall-cmd --permanent --new-service=chromecast
	firewall-cmd --permanent --service=chromecast --set-description=Chromecast
	firewall-cmd --permanent --service=chromecast --set-short=chromecast
	firewall-cmd --permanent --service=chromecast --add-port=32768-61000/udp
	firewall-cmd --permanent --service=chromecast --add-port=8008-8009/tcp
	firewall-cmd --permanent --service=chromecast --add-source-port=32768-61000/udp

	firewall-cmd --permanent --new-service=chromecast-ssdp
	firewall-cmd --permanent --service=chromecast-ssdp --set-description="Chromecast SSDP"
	firewall-cmd --permanent --service=chromecast-ssdp --set-short=chromecast-ssdp
	firewall-cmd --permanent --service=chromecast-ssdp --add-port=1900/udp
	firewall-cmd --permanent --service=chromecast-ssdp --set-destination=ipv4:239.255.255.250/32

	firewall-cmd --permanent --zone=home --add-service=chromecast
	firewall-cmd --zone=home --add-service=chromecast

	firewall-cmd --permanent --zone=home --add-service=chromecast-ssdp
	firewall-cmd --zone=home --add-service=chromecast-ssdp

        firewall-cmd --permanent --direct --add-rule ipv4 filter INPUT 0 -m udp -p udp -m pkttype --pkt-type multicast -j ACCEPT
        firewall-cmd --direct --add-rule ipv4 filter INPUT 0 -m udp -p udp -m pkttype --pkt-type multicast -j ACCEPT

	firewall-cmd --set-default-zone=home
	firewall-cmd --reload
}

if test -e /dev/fedora*
then
  echo "-> lvextend -l +100%FREE /dev/fedora*/root"
  lvextend -l +100%FREE /dev/fedora*/root
  echo "-> xfs_growfs /dev/fedora*/root"
  xfs_growfs /dev/fedora*/root
fi

echo "fastmirror=1" | tee -a /etc/dnf/dnf.conf
echo "max_parallel_downloads=10" | tee -a /etc/dnf/dnf.conf

echo "-> yum update -y"
yum update -y

echo "-> dnf groupinstall \"GNOME\" -y"
dnf groupinstall "GNOME" -y
echo "-> dnf install dbus-x11 terminator libreoffice libreoffice-langpack-nl snapd timeshift gnome-tweaks git gh awscli2 fedora-workstation-repositories cups quentier -y"
dnf install dbus-x11 terminator libreoffice libreoffice-langpack-nl snapd timeshift gnome-tweaks git gh awscli2 fedora-workstation-repositories cups quentier -y
echo "-> dnf group install --with-optional virtualization -y"
dnf group install --with-optional virtualization -y
echo "-> dnf config-manager --set-enabled google-chrome"
dnf config-manager --set-enabled google-chrome 
echo "-> dnf install google-chrome-stable -y"
dnf install google-chrome-stable -y

# VSCode via yum
VSCODE_REPO_FILE=/etc/yum.repos.d/vscode.repo
echo "[VScode]" > $VSCODE_REPO_FILE
echo "name=vscode" >> $VSCODE_REPO_FILE
echo "baseurl=https://packages.microsoft.com/yumrepos/vscode" >> $VSCODE_REPO_FILE
echo "enabled=1" >> $VSCODE_REPO_FILE
echo "gpgcheck=1" >> $VSCODE_REPO_FILE
echo "gpgkey=https://packages.microsoft.com/keys/microsoft.asc" >> $VSCODE_REPO_FILE
dnf check-update
dnf install code -y

# MS-Teams via yum not possible, packages directory is missing

# echo "-> ln -s /var/lib/snapd/snap /snap"
# ln -s /var/lib/snapd/snap /snap
# echo "-> sleep 20"
# sleep 20
# echo "-> snap install notepad-plus-plus"
# snap install notepad-plus-plus
# echo "-> snap install code --classic"
# snap install code --classic
# snap install teams-for-linux

echo "-> /etc/hosts"
echo "192.168.68.70 nas" >> /etc/hosts
echo "192.168.68.66 gebruiker-pc" >> /etc/hosts

echo "-> NAS"
mkdir /mnt/nas

SCRIPTFILE="/root/backup.sh"
echo '#!/bin/bash' > ${SCRIPTFILE}
echo 'mount -t cifs -o credentials=/etc/smbcredentials/nas.cred,uid=1000,gid=1000,file_mode=0777,dir_mode=0777 //nas/Backup/eigen-linux-pc /mnt/nas' >> ${SCRIPTFILE}
echo 'MONTH="$(date +%2m)"' >> ${SCRIPTFILE}
echo 'BACKUP_DIR="/mnt/nas/${MONTH}/"' >> ${SCRIPTFILE}
echo 'mkdir -p "${BACKUP_DIR}"' >> ${SCRIPTFILE}
echo 'find . -type l -exec rm {} \;' >> ${SCRIPTFILE}
echo 'find . -name node_modules -type d -exec rm {} \;' >> ${SCRIPTFILE}
echo 'cp -v -r /clone "${BACKUP_DIR}/clone"' >> ${SCRIPTFILE}
echo 'cp -v -r ~frederique/.kiro "${BACKUP_DIR}/.kiro"' >> ${SCRIPTFILE}
echo 'cp -v -r ~frederique/Downloads "${BACKUP_DIR}/downloads"' >> ${SCRIPTFILE}

chmod 700 ${SCRIPTFILE}

SCRIPTFILE="/root/mount.sh"
echo '#!/bin/bash' > ${SCRIPTFILE}
echo 'mount -t cifs -o credentials=/etc/smbcredentials/nas.cred,uid=1000,gid=1000,file_mode=0777,dir_mode=0777 //nas/Backup/eigen-linux-pc /mnt/nas' >> ${SCRIPTFILE}
chmod 700 ${SCRIPTFILE}

echo "-> systemctl enable --now cups"
systemctl enable --now cups

echo "-> systemctl enable --now libvirtd"
systemctl enable --now libvirtd
echo "-> mkdir /clone"
mkdir /clone
echo "-> chmod a+rwx /clone"
chmod a+rwx /clone
echo "-> chown -R frederique:frederique /clone"
chown -R frederique:frederique /clone"

echo "-> Slack"
flatpak install flathub com.slack.Slack -y

echo "--> az cli"
rpm --import https://packages.microsoft.com/keys/microsoft.asc
dnf install -y https://packages.microsoft.com/config/rhel/9.0/packages-microsoft-prod.rpm
dnf install -y azure-cli

echo "--> DrawIO"
dnf install wget curl -y
curl -s https://api.github.com/repos/jgraph/drawio-desktop/releases/latest | grep browser_download_url | grep '\.rpm' | cut -d '"' -f 4 | wget -i -
dnf install ./drawio-x86_64-*.rpm -y

echo 'Manual steps:'

echo "-> firewall_settings_chromecast"
firewall_settings_chromecast

echo "-> Draw io"
curl -s https://api.github.com/repos/jgraph/drawio-desktop/releases/latest | grep browser_download_url | grep '\.rpm' | cut -d '"' -f 4 | wget -i -
yum install ./drawio-x86_64-*.rpm -y

echo "-> Terraform"
cd /tmp
wget -O- https://rpm.releases.hashicorp.com/fedora/hashicorp.repo | sudo tee /etc/yum.repos.d/hashicorp.repo
yum list available | grep hashicorp
dnf -y install terraform

echo "-> minikube"
cd /tmp
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
install minikube-linux-amd64 /usr/local/bin/minikube && rm -f minikube-linux-amd64
dnf install kubectl -y
cd -

echo "-> yum update -y"
yum update -y
echo "-> systemctl set-default graphical.target"
systemctl set-default graphical.target



echo "-> Permissions for part 2"
chown frederique:frederique /opt

SECOND_PART=/home/frederique/install-laptop-part2.sh
echo ""
echo "==="
echo "Switching to graphical mode. Read ${SECOND_PART} for second part + manual post-install actions"
echo "(as normal user)"
echo "Press enter"
echo "==="
curl https://raw.githubusercontent.com/FrederiqueRetsema/laptop-fedora/main/install-laptop-part2.sh > $SECOND_PART

read a
echo "-> systemctl isolate graphical.target"
systemctl isolate graphical.target

