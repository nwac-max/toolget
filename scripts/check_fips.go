package main

import (
       "os"

       "gitlab.com/gitlab-org/labkit/fips"
)

func main() {
       if !fips.Check() {
               os.Exit(1)
       }
}