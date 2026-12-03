#!/bin/bash

set -eou pipefail

# ===================================================================================
# This script does 2 things:
#
# 1. Sets up the floci environment 
# 2. Sets up AWS S3 remote backend option using a backend.txt file 
#    that should live in the same directory as this script. It runs terraform init
#    to set up the s3 bucket and dynamodb table (which would ideally already exist
#    in the main.tf file). After that, it injects the backend setup code into the 
#    main.tf file and run tf init and tf apply right after.
# ===================================================================================

INSERTION_LINE=2
INSERTION_LENGTH=$(cat backend.txt | wc -l)

run_terraform(){
	terraform init -input=false "$@"
	terraform apply -auto-approve
}

backend_config_cleanup(){
	echo -e "\nRemote backend setup found. Cleaning up..."
	sed -i "$(($INSERTION_LINE +1)),$((INSERTION_LENGTH + INSERTION_LINE))d" main.tf
}

add_s3_backend_setup(){
	cat backend.txt | sed  -i "${INSERTION_LINE}r /dev/stdin" main.tf
}

# # Run floci start to check if it exists
# echo -e "\nStarting up floci..."

# if ! floci --version  > /dev/null 2>&1; then
# 	echo -e "\nFloci not found. Install floci first"
# 	exit 0
# fi

# if floci start > /dev/null 2>&1; then
# 	echo -e "\nFloci started successfully"
# 	eval $(floci env)
# else
# 	echo -e "\nFloci already started"
# fi

# Removing terraform state files locally to prevent collision
echo -e "\n\e[1;33mWARNING: This script will delete any local Terraform statefiles locally, and it will add content to the main.tf file at line 2\nYou can cancel [CTRL+C] in 6 Seconds\033[0m"
for i in {9..0}; do
	sleep 1
	printf "\r$i"
done

if rm -r .terraform* terraform.state* 2> /dev/null; then
	echo -e "\nterraform statefiles and .terraform directory found"
else
	echo -e "\nNo terraform statefiles and/or .terraform directory found"
fi

# Setting up terraform S3 Backend

if sed -n '3p' main.tf | grep -qw "backend" ; then
	backend_config_cleanup
fi

#Setup the S3 bucket and dynamoDB table
if ! aws s3 ls | grep -qw "tf-state-store"; then
	echo -e "S3 bucket not found. Creating S3 remote backed resource..."
	run_terraform
else 
	echo -e "S3 remote backend bucket detected. Migrating backend"
fi

#Populate the main.tf file with the backend
add_s3_backend_setup

#Run the terraform setup again
run_terraform -force-copy

