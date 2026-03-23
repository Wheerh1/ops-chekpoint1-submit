#!/bin/bash

LOG_FILE="user_onboarding_audit.log"


log_message () {
	local message="$1"
	local timestamp
	timestamp=$( date '+%Y-%m-%d %H:%M:%S')
	echo "[ $timestamp ] $message " | tee -a " $LOG_FILE "
}

#takes args username and shell
#creates a new user with given shell if user doesnt exist or 
#updates an existing user with the new shell
process_user(){
	#give args in order username, shell
	id "$1" &>/dev/null && echo "exists" || echo "does not exist"

	if [[ $? = 0 ]]; then
		# Validate that the shell exists on this system
		if ! grep -qx "$shell" /etc/shells; then
		log_message "WARNING: Shell '$shell' not in /etc/shells -- proceeding anyway"
		fi
		sudo usermod -s "$2" "$1"
		log_message "user $1 exists -modifying shell"
	else
		sudo useradd -m -s "$2" "$1"
		log_message "user $1 not exist - creating user"
	fi

	#create directory if not exist
	[ ! -d "/home/$1" ] && sudo mkdir -p "home/$1"

	#set correct ownership and permissions
	sudo chown "$1":"$1" "/home/$1"
	sudo chmod 700 "/home/$1"
	log_message "home dir created if not exist"
}


#takes args user and group
#adds the given user to specified groups and creates their project directories.
process_group(){
	#input user, group
	getent group "$2" &>/dev/null || sudo groupadd "$2"

	sudo usermod -aG "$2" "$1"
	groups "$1"

	#creates proj dir if ! exist
	[ ! -d "/opt/projects/$1" ] && sudo mkdir -p "opt/projects/$1"
	sudo chown "$1":"$2" "./opt/projects/$1"
	sudo chmod 750 "./opt/projects/$1"
	log_message "proj dir created if not exist"
}

#main loop - reads input csv, validates it, and feeds to the user creation and group creation functions
while IFS=',' read -r username groupname shell; do
	#username, groupname, shell are noew seperate veriables
	if ! [[ "$username" =~ ^[a-z][a-z0-9_-]{0,31}$ ]]; then
	log_message "ERROR: Invalid username '$username' -- skipping"
	continue # skip to next loop iteration
	fi

	# Check all fields are non-empty
	if [[ -z "$username" || -z "$groupname" || -z "$shell" ]]; then
	log_message "ERROR: Missing field(s) in record -- skipping"
	continue
	fi

	log_message "Processing: $username"
	process_user "$username" "$shell"
	process_group "$username" "$groupname"

	log_message "$username processed"
done < users.csv

