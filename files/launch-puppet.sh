#!/bin/sh

# Not `-t`: --test forces show_diff on (and wins over --no-show_diff), which writes the content
# of every file Puppet manages into the log. These are the flags --test stands for, minus that.
/opt/puppetlabs/bin/puppet agent --onetime --no-daemonize --verbose --no-usecacheonfailure --no-splay --detailed-exitcodes --logdest /root/puppet.log

if [[ "$?" != 2 ]]; then
  pkill -f /bin/puppet
  /opt/puppetlabs/bin/puppet agent --onetime --no-daemonize --verbose --no-usecacheonfailure --no-splay --detailed-exitcodes --logdest /root/puppet.log
fi 

