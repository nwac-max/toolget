#!/bin/bash

if [ -f '/proc/sys/crypto/fips_enabled' ];
then
  FIPS_KERNEL_BASE=$(cat /proc/sys/crypto/fips_enabled)
  if [[ "$FIPS_KERNEL_BASE" -eq 1 ]];
  then
    FIPS_KERNEL=true
  else
    FIPS_KERNEL=false
  fi
else
  FIPS_KERNEL=false
fi


if [ -f "/opt/gitlab/embedded/bin/ruby" ];
then
  FIPS_RUBY=$(/opt/gitlab/embedded/bin/ruby -e "require 'openssl'; puts OpenSSL.fips_mode")
elif command -v ruby &> /dev/null ;
then
  FIPS_RUBY=$(ruby -e "require 'openssl'; puts OpenSSL.fips_mode")
else
  FIPS_RUBY='Ruby not installed'
fi

if command -v go &> /dev/null ;
then
  if eval go run check_fips.go
  then
    FIPS_GO='true'
  else
    FIPS_GO='false'
  fi
else
  FIPS_GO='Go not installed'
fi

echo "Kernel in FIPS mode: " $FIPS_KERNEL "; Embedded GitLab Ruby in FIPS mode: " "$FIPS_RUBY" "; Go in FIPS mode: " "$FIPS_GO"