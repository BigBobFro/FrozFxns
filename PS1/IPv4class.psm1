<#
.TITLE
    IPv4 Class and useful functions; Part of Fro's Functions (FrozFxns)

.DESCRIPTION
    A collection of useful functions created and curated by da Fro

.NOTES
    Author      :   Fro
    Date        :   01 June 2026
    Git         :   https://github.com/BigBobFro
    Version     :   1.2

.CHANGELOG
    1.0         = [01 Jun 2026] Module created
    1.1         = [05 Jun 2026] Text to List Function added
    1.2         = [01 Dec 2026] Added Convert_IPrangeToCIDR, CountTargetsIP, and CIDR2IPrange. Removed 'ReduceIPv4Range' as was a incomplete WIP.

.USAGE
    Include "Include-module '<path>\IPv4class.psm1'" near the beginning 
    of any script and call these functions as if they were defined within your own code.

    See code for individual function usage

.LICENSE
    Free to use as long as it is kept whole to preserve authorship
    If includes are impossible in a secure environment, sections of code may be used, so long as
        they are cited via comments in the code where they are used.

#>

Class IPv4{
    [int]$Oct1
    [int]$Oct2
    [int]$Oct3
    [int]$Oct4

    IPv4([string]$ipIN){
        $octets = $ipIN.Split(".")
        if ($octets.Count -eq 4) {
            $this.Oct1 = [int]$octets[0]
            $this.Oct2 = [int]$octets[1]
            $this.Oct3 = [int]$octets[2]
            $this.Oct4 = [int]$octets[3]
        } 
        else { Write-Error "Invalid IP address format: $ipIN" }
    }
    [void] Validate(){
        $InvalidProps = @()
        foreach($prop in @("Oct1","Oct2","Oct3","Oct4")){
            if($this.$prop -lt 0 -or $this.$prop -gt 255){ $InvalidProps += $prop }
        }
        if ($InvalidProps) {
            $Message = "Invalid IP address values for properties: $($InvalidProps -join ', ')`nValues must be between 0 and 255."
            throw $Message
        }
    }
    [bool] IsValid(){
        return $(($this.Oct1 -ge 0 -and $this.Oct1 -le 255) -and `
                ($this.Oct2 -ge 0 -and $this.Oct2 -le 255) -and `
                ($this.Oct3 -ge 0 -and $this.Oct3 -le 255) -and `
                ($this.Oct4 -ge 0 -and $this.Oct4 -le 255))
    }
    [string] ToBITS(){
        $bits1 = [Convert]::ToString($this.Oct1, 2).PadLeft(8, '0')
        $bits2 = [Convert]::ToString($this.Oct2, 2).PadLeft(8, '0')
        $bits3 = [Convert]::ToString($this.Oct3, 2).PadLeft(8, '0')
        $bits4 = [Convert]::ToString($this.Oct4, 2).PadLeft(8, '0')
        return "$bits1 $bits2 $bits3 $bits4"
    }
    [string] ToString(){ return "$($this.Oct1).$($this.Oct2).$($this.Oct3).$($this.Oct4)" }
    [bool] Before([ipv4]$that){
        if($this.Oct1 -lt $that.Oct1){ return $true }
        elseif($this.Oct1 -eq $that.Oct1){
            if($this.Oct2 -lt $that.Oct2){ return $true }
            elseif($this.Oct2 -eq $that.Oct2){
                if($this.Oct3 -lt $that.Oct3){ return $true }
                elseif($this.Oct3 -eq $that.Oct3){
                    return $($this.Oct4 -lt $that.Oct4)
                }
            }
        }
        return $false
    }
    [bool] Same([ipv4]$that){
        return $(($this.Oct1 -eq $that.Oct1) -and `
                ($this.Oct2 -eq $that.Oct2) -and `
                ($this.Oct3 -eq $that.Oct3) -and `
                ($this.Oct4 -eq $that.Oct4))
    }
    [bool] After([ipv4]$that){
        if($this.Oct1 -gt $that.Oct1){ return $true }
        elseif($this.Oct1 -eq $that.Oct1){
            if($this.Oct2 -gt $that.Oct2){ return $true }
            elseif($this.Oct2 -eq $that.Oct2){
                if($this.Oct3 -gt $that.Oct3){ return $true }
                elseif($this.Oct3 -eq $that.Oct3){
                    return $($this.Oct4 -gt $that.Oct4)
                }
            }
        }
        return $false
    }
    [IPv4] Increment([int]$num){
        $debug = $false
        if($this.same([ipv4]"255.255.255.255")){ RETURN $null }
        [ipv4]$current = $this
        
        if($debug){ write-host "Current IP: $current | Num: $num" }
        if($num -lt 0){ 
            <# Subtraction #> 
            for($i = 0; $i -gt $num; $i--){
                if($debug){ write-host "Current IP: $current | Num: $num | Counter: $i" }
                if($current.Oct4 -eq 0) {
                    $current.Oct4 = 255
                    if($current.Oct3 -eq 0){
                        $current.Oct3 = 255
                        if($current.Oct2 -eq 0){
                            $current.Oct2 = 255
                            if($current.oct1 -eq 0){ $current.Oct1 = 0}
                            else{ $current.Oct1-- }
                        }
                        else { $current.Oct2-- }
                    } else { $current.Oct3-- }
                } else { $current.Oct4-- }
            }
            RETURN $($current)
        } else { 
            <# Addition #> 
            for($i = 0; $i -lt $num; $i++){
                if($debug){ write-host "Current IP: $current | Num: $num | Counter: $i" }
                if($current.Oct4 -eq 255) {
                    $current.Oct4 = 0
                    if($current.Oct3 -eq 255){
                        $current.Oct3 = 0
                        if($current.Oct2 -eq 255){
                            $current.Oct2 = 0
                            if($current.oct1 -eq 255){ $current.Oct1 = 255}
                            else{ $current.Oct1++ }
                        }
                        else { $current.Oct2++ }
                    } else { $current.Oct3++ }
                } else { $current.Oct4++ }
            }
            RETURN $($current)
        }
    }
    [string] Clear(){
        $this.Oct1 = $null
        $this.Oct2 = $null
        $this.Oct3 = $null
        $this.Oct4 = $null
        RETURN [VOID]
    }
}

Function TextToList{
    # Takes a string and returns an array of the IPv4 addresses contained within it
    param([string]$inString = $null)
    
    [array]$outputArray = @()
    
    if([string]::IsNullOrEmpty($inString)){ write-host "Nothing passed.  Nothing to do."; exit 37 }
    else {
        $workingString = $inString.replace("`n",",")
        $units = $workingString.split(",")

        $SingleHost = 0
        $RangeCount = 0

        foreach($unit in $units){
            if($unit.IndexOf("-") -lt 0){
                ## Single IP address
                if($unit -as [ipv4]){
                    $outputArray += [ipv4]$unit
                    $singleHost++
                } else { write-host "Invalid IP address format: $unit" }
            } else {
                if($debug){ write-host "IP Range: $unit";$rangecount++ }
                ## Range of IP Addresses
                $RangeParts = $Unit.split("-")
                [ipv4]$startIP = $RangeParts[0]
                [ipv4]$endIP = $RangeParts[1]
                [ipv4]$current = $StartIP
                
                $exitLoop = $false
                do{
                    if($debug){ write-host "Current IP: $current" }
                    if($current.Oct1 -eq $endIP.Oct1){
                        if($debug){write-host "Oct1 Match"}
                        if($current.Oct2 -eq $endIP.Oct2){
                            if($debug){write-host "Oct1-2 Match"}
                            if($current.Oct3 -eq $endIP.Oct3){
                                if($debug){ write-host "Oct1-3 Match" }
                                $outputArray += $current
                                $current.Oct4++
                            } else {
                                if($debug){ write-host "Oct3 no Match" }
                                $outputArray += $current
                                if($current.Oct4 -eq 255){
                                    $current.Oct3++
                                    $current.Oct4 = 0
                                } else { $current.Oct4++ }
                            }
                        } else {
                            if($debug){ write-host "Oct2 no Match" }
                            $outputArray += $current
                            if($current.Oct4 -eq 255){
                                if($current.Oct3 -eq 255){
                                    $current.Oct2++
                                    $current.Oct3 = 0
                                } else { $current.Oct3++}
                                $current.Oct4 = 0
                            } else { $current.Oct4++ }
                        }
                    } else{
                        if($debug){ write-host "Oct1 no Match" }
                        $outputArray += $current
                        if($current.Oct4 -eq 255){
                            if($current.Oct3 -eq 255){
                                if($current.Oct2 -eq 255){
                                    $current.Oct1++
                                    $current.Oct2 = 0
                                } else { $current.Oct2++ }
                                $current.Oct3 = 0
                            } else { $current.Oct3++}
                            $current.Oct4 = 0
                        }
                    }

                    ## Loop Breakers
                    $tempb4 = $($current.Before($endIP))
                    $tempSA = $($current.Same($endIP))
                    if($debug){ write-host "Before: $tempb4 | Same: $tempSA" }
                    if($tempb4){
                        if($debug){ write-host "Running B4" }
                        $ExitLoop = $false
                    } elseif($tempSA){
                        if($debug){ write-host "Running Same" }
                        $outputArray += $current
                        $ExitLoop = $true
                    } else { $ExitLoop = $true }
                } until ($ExitLoop)
            }
        }
    }
    if($debug){ write-host "Stats == Single Hosts: $singleHost | Ranges: $RangeCount" }
    RETURN $outputArray
}


Function Convert-IPrangeToCIDR {
    [CmdletBinding()]
    param(
        [Parameter (Mandatory)]
        [string]$StartIP,
        [Parameter (Mandatory)]
        [string]$EndIP
    )

    Function Convert-IPToUInt32 {
        param ([string]$IP)

        $bytes = [System.Net.IPAddress]::Parse($IP).GetAddressBytes()
        
        if ($bytes.Count -ne 4) { throw "Only IPv4 addresses are supported: $IP" }
        return ([uint64]$bytes[0] -shl 24   -bor 
                ([uint64]$bytes[1] -shl 16) -bor
                ([uint64]$bytes[2] -shl 8)  -bor
                ([uint64]$bytes[3])
        )
    }

    Function Convert-Uint32toIP{
        param([Uint64]$value)

        return '{0}.{1}.{2}.{3}' -f `
            (($value -shr 24) -band 255),
            (($value -shr 16) -band 255), 
            (($value -shr 8) -band 255), 
            ($value -band 255)
    }

    $start  = Convert-IPToUInt32 $startIP
    $end    = Convert-IPToUInt32 $endIP

    if($start -gt $end){Throw "StartIP must be less than or equal to EndIP"}

    while ($start -le $end) {
        # Largest CIDR block aligned to the current address
        if($start -eq 0){ $blockSize = [uint64]4294967296}
        else{$blockSize = $start -band (-$start)}

        $remaining = $end - $start + 1

        while($blockSize -gt $remaining){$blockSize = $blockSize / 2}

        # Calculate Prefix length
        $prefix = 32
        $size   = $blockSize

        while($size -gt 1){
            $prefix--
            $size = $size / 2
        }
        '{0}/{1}' -f (Convert-Uint32toIP $start), $prefix

        $start+= $blocksize
    }
}

Function CountTargetsIP { 
    param( [string]$InputString = $null, [switch]$Debug ) 
    $retVal     = 0 

    if($null -eq $InputString){
        write-host "Nothing passed nothing to do."
        RETURN $retVal 
    }else{
        if($InputString.IndexOf("`n") -ge 0){
            $InputString = $InputString.Replace("`n", ",")
            if($debug){write-host "Current input string: $InputString"}
        }
        $unitCount = 1
        foreach($unit in $($InputString.ToString() -split " |`n|,")){
            if($unit.IndexOf("/") -ge 0){                                   ### Count CIDR block addresses
                $CIDR       = $($unit -split "/")[1]
                $tempCount  = [math]::Pow(2, $(32 - $CIDR))
                if($debug){write-host "$unitCount :: Added $tempCount for $unit"}
                $retVal     += $tempCount
            }elseif($unit.IndexOf("-") -ge 0){                              ### Count IP Range addresses
                $tempCount  = 1
                $splitRange = $unit -split "-"
                $IPstart    = [ipv4]$splitRange[0]
                $IPend      = [ipv4]$splitRange[1]

                $tempCount  += ($IPend.oct1 - $IPstart.oct1) * ([math]::Pow(2, 24))
                $tempCount  += ($IPend.oct2 - $IPstart.oct2) * ([math]::Pow(2, 16))
                $tempCount  += ($IPend.oct3 - $IPstart.oct3) * ([math]::Pow(2, 8))
                $tempCount  += ($IPend.oct4 - $IPstart.oct4)

                if($debug){write-host "$unitCount :: Added $tempCount for $unit"}
                $retVal     += $tempCount
            }else{                                                          ### Count individual IP addresses
                if($debug){write-host "$unitCount :: Added 1 for $unit"}
                $retVal++
            }
            $tempCount      = 0
            $unitCount++
        }
        RETURN $retVal
    }
}


Function CIDR2IPrange{
    param([array]$InputObject, 
            $SNthreshold = 0,           ## SNthreshold is where the reducing of CIDR to Ranges will cut off.  Any subnet equal or larger (smaller value) will be ignored
            [switch]$Status,            ## Output status during calculations and reductions
            [switch]$Debug
    )

    $starttime              = Get-Date
    [array]$ArrayOutput     = @()
    [array]$FinalOutput     = @()
    $statusThreshold        = 1000      ## Interval period to report status if $status switch is passed

    ## Override Switch param for status when item count is excessive (20x report threshold)
    if($($($InputObject.Count) -gt ($statusThreshold * 20)) -and $(!$Status)){$Status = $true}

    $i = 1
    if($Status){ write-host "Input lines to process: $($InputObject.Count)" }
    foreach($block in $InputObject){
        $ignore     = $false
        $skip       = $false
        $parts      = $block -split "/"

        ## Add items to skip or ignore
        ## Skip Processing
        ## Non-CIDR lines
        if($block.IndexOf("/") -lt 0){$skip = $true}
        ## CIDR Blocks bigger (smaller value) than threshold
        if($parts[1] -le $SNthreshold){$skip = $true}

        ## Ignore (poor data or commented text)
        ## Blank or commented items
        if([string]::IsNullOrEmpty($block) -or $block.StartsWith("#")){$ignore = $true}
        ## Bad Subnets
        if($parts[1] -lt 0 -or $parts[1] -gt 32){$ignore = $true}

        if(!$skip -and !$ignore){                                   ## Processing valid CIDR blocks
            if($debug){write-host "`nProcessing line $i`: $block"}
            [int]$subnet    = $parts[1]
            $startIP        = [ipv4]$parts[0]
            $endIP          = [ipv4]$parts[0]
            if($debug){write-host "Starting Values: $startIP`n$(" ".PadLeft(17))$endIP"}

            if($subnet-lt 8){$endIP.oct1 = $startIP.oct1 + $([math]::Pow(2, $(8 - $subnet)) - 1);$subnet=8}
            if($debug){write-host $endIP.ToString()}
            if($subnet -lt 16){$endIP.oct2 = $startIP.oct2 + $([math]::Pow(2, $(16 - $subnet)) - 1);$subnet=16}
            if($debug){write-host $endIP.ToString()}
            if($subnet -lt 24){$endIP.oct3 = $startIP.oct3 + $([math]::Pow(2, $(24 - $subnet)) - 1);$subnet=24}
            if($debug){write-host $endIP.ToString()}
            if($subnet -lt 32){$endIP.oct4 = $startIP.oct4 + $([math]::Pow(2, $(32 - $subnet)) - 1)}
            if($debug){write-host $endIP.ToString()}

            $tempString     = $startIP.ToString()+"-"+$endIP.ToString()
            $ArrayOutput    += $tempString
        }elseif($skip){                                             ## Add entries that don't need to be de-CIDR'd, but only if not blank
            $ArrayOutput    += $block
        }                                                           ## Do nothing with Ignore
        $i++                                                            ## Count the line items processed  
        if($Status -and $( [int]$i/$statusThreshold -eq [decimal]$i/$statusThreshold)){write-host "`rTotal Lines Processed: $i" -NoNewLine}
    }

    ## Sort New List
    $ArrayOutput = $ArrayOutput | sort { [version]$(if($_.IndexOfAny([char[]]@('-','/')) -gt 0){$($_ -split '[/-]')[0]}else{$_}) }
    if($Status){write-host "`nCurrent Processing Time $($(get-date)-$($starttime))"}

    ## Merge Adjacent ranges
    if($Status){write-host "`nOutput Lines to Process: $($ArrayOutput.Count)"}
    for($c=0;$c -le $($ArrayOutput.Count-1);$c++){
        $skip       = $false
        $noMerge    = $false
        if($debug){write-host "Current counter: $c; Current block item: $($ArrayOutput[$c])";Read-Host}
        if($ArrayOutput[$c].IndexOf('/') -ge 0){$skip = $true}
        elseif($ArrayOutput[$c].IndexOf('-') -lt 0){$skip = $true}
        else{
            $WS     = [ipv4]$($ArrayOutput[$c] -split "-")[0]
            $WE     = [ipv4]$($ArrayOutput[$c] -split "-")[1]
            do{
                $n = $c + 1         ## Set Next list item
                if($debug){
                    Write-Host "Current Next Counter: $n"
                    Write-Host "Current: $($ArrayOutput[$c])`nNext:    $($ArrayOutput[$n])"
                    Write-Host "working: $WS-$WE"
                    Read-Host
                }
                if( $n -gt $($ArrayOutput.count - 1)){$noMerge = $true}         ## End of list
                else{
                    if($ArrayOutput[$n].IndexOf('/') -ge 0){$noMerge = $true}
                    else{
                        if($ArrayOutput[$c].IndexOf("-") -lt 0){
                            $CS = [ipv4]$($ArrayOutput[$c])
                            $CE = $WS
                        }else{
                            $CS = [ipv4]$($ArrayOutput[$c] -split "-")[0]
                            $CE = [ipv4]$($ArrayOutput[$c] -split "-")[1]
                        }
                        if($ArrayOutput[$n].IndexOf("-") -lt 0){
                            $NS = [ipv4]$($ArrayOutput[$n])
                            $NE = $NS
                        }else{
                            $NS = [ipv4]$($ArrayOutput[$n] -split "-")[0]
                            $NE = [ipv4]$($ArrayOutput[$n] -split "-")[1]
                        }
                        if( $( $( $CE.Increment(1) ).Same($NS) ) -ne $true){$noMerge = $true;if($debug){write-host "no merge"}}
                        else{
                            ## Merging
                            if($debug){write-host "Merging: $WE -eq $($NS)"}
                            $WE = $NE
                            if($debug){write-host "New working: $WS-$WE"}
                            $c++
                            if($debug){write-host "Current Counter: $c"}
                            $noMerge = $false
                        }
                    }
                }
            }until($noMerge -or $($c -eq $($ArrayOutput.Count)))

            if($debug){write-host "Adding item: $WS - $WE"}
            if($WE.same($WS)){$FinalOutput += $WS}                      ## Add only the single IP to final output if range is a single IP in length
            else{$FinalOutput += $($WS.ToString()+"-"+$WE.ToString())}
        }
        if($skip){$FinalOutput += $ArrayOutput[$c]}
        if($Status -and $([int]$($c/$statusThreshold) -eq [decimal]$($c/$statusThreshold))){write-host "`rOutput Lines Processed: $($c)" -NoNewline}
    }
    if($status){write-host "Total Processing Time: $($(get-date)-$($starttime))"}
    RETURN $FinalOutput
}


Exit 0

##########################
### Usage Examples and ###
###   Debugging tools  ###
##########################

Convert-IPrangeToCIDR -StartIP "192.168.1.1" -EndIP "192.168.3.255"

$TestListData   = @("192.168.3.0/24","192.168.8.0/22","192.168.12.0/25","192.168.15.5-192.168.16.25","209.98.98.98","192.168.2.128/25")
$inputobject = $TestListData

CountTargetsIP $TestListData

CIDR2IPrange $TestListData 


