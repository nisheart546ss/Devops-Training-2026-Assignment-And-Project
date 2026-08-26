#!/bin/bash

find / -name "conf.d" 2>/dev/null | sed 's/\//\*/g'
