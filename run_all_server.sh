#!/bin/bash

SERVER_LIST="./server_list"
VERBOSE=false
SUDO=false
DRY_RUN=false

# This script run a given command on multiple remote server using SSH
# Server name is read from a server list file
# SSH key authenticaiton should be configured before running this script 

# Usage of this script
usage() {

	echo "${0} [-nvs] [-f FILE] COMMAND." >&2
	echo "execute COMMAND as a single command on every server prodivded." >&2
	echo "-f FILE use FILE for the list of servers." >&2
	echo "-n Dry run mode." >&2
	echo "-v Verbose mode" >&2
	echo "-s Execute COMMAND using sudo." >&2
	exit 1
}

# User has the option use f and provide their own script, if not a defaul list of server is provided

while getopts f:nsv OPTION
do 
	case "${OPTION}" in 
		f)
			SERVER_LIST="${OPTARG}"
			;;
		v)
			VERBOSE=true
			;;
		s)
			SUDO=true
			;;
		n)
			DRY_RUN=true
			;;
		*)
			usage 
			;;
	esac
done

shift "$(( OPTIND -1 ))"

# Make sure a COMMAND is provided 
if [[ "${#}" -eq 0 ]]
then
	usage
fi 

# Store all of the command in 1 string

EXE_COMMAND="${*}" 
EXIT_STATUS=0

# Check if provided file is open and readable 
if [[ ! -r  "${SERVER_LIST}" ]] 
then
	echo "${SERVER_LIST} cannot be open" >&2 
	exit 1
fi

# SSH into each server in the server list and execute command 
while read -r SERVER
	do
		# echoing current server in the server file 
		if [[ $VERBOSE = true ]]
		then
			echo "${SERVER}"
		fi
		
		if [[ $SUDO = true ]]
		then
			SSH_COMMAND="ssh -o ConnectTimeout=2 ${SERVER} sudo ${EXE_COMMAND}"
		else
			SHH_COMMAND="ssh -o ConnectTimeout=2 ${SERVER} ${EXE_COMMAND}"
		fi

		if [[ $DRY_RUN = true ]] 
		then
			echo "DRY RUN : ${SSH_COMMAND}"
		else
			${SSH_COMMAND}
			SSH_EXIT_STATUS="${?}"

			if [[ "${SSH_EXIT_STATUS}" -ne 0 ]]
			then
				echo "Execution of ${SERVER} failed." >&2
				EXIT_STATUS=${SSH_EXIT_STATUS}
			fi
		fi
	done < "${SERVER_LIST}"
