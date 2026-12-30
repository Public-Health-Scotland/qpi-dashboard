# check_extracts.R 
# Tests data extracts for new SCRIS QPIs dashboard updates. 
# Clare Taylor, October 2026

# Are all lookup QPIs in new_data for a particular year (& vice versa)? -------

source("code/housekeeping.R")

# get test : fake xlsx with pos & neg controls : lookup_cft_test.xlsx
# in lookup_test_cft edited "QPI 9: First-line Chemotherapy" to read "QPI 99: test qpi not in boxi"

test_data_folder <- here("/PHI_conf", "CancerGroup2", "Cancer_QPIs", "Data", 
												 "new_process", "testing", "TEST_updates", 
													"TEST_tsg_2026")

test_lookup_fpath <- here(test_data_folder, 
													"lookup", "lookup_cft_test.xlsx") 

# get test lookup
test_false_lookup <- import_lookup(test_lookup_fpath) |> 
	select(-SurgDiag)  # edited original from hb_hosp_qpi.R has 35 to 44


# Check there is always just one year's worth of data to be read in. 
if (length(new_years) > 1) {
	stop("More than one Cyear detected in housekeeping file. 
          This script is designed to process one year's data at a time.")
}

# Real new lookup file, listing the actual QPIs 

lookup <- import_lookup(lookup_fpath) |> 
	select(-SurgDiag) 

# new data
# For troubleshooting when files cannot be read in, 
# check each one for error messages, separately
file1_new_data <- import_extracts(data_folder, extracts_filenames[1]) 
file2_new_data <- import_extracts(data_folder, extracts_filenames[2]) 
file3_new_data <- import_extracts(data_folder, extracts_filenames[3]) 
file4_new_data <- import_extracts(data_folder, extracts_filenames[4]) 

# Read in the new data in the usual way, from all the extracts at once
new_data <- import_extracts(data_folder, extracts_filenames) 

# exploration 
names(new_data)  #"qpi""cyear" "numerator""nr_for_numerator" "denominator"         
sort(unique(new_data$qpi)) 

# test 1 are all QPIs in the real lookup (for the relevant specific year) present in the new_data?
abbrev_lookup <-lookup %>% filter(cyear %in% new_years) 
# Check for duplicate rows in the lookup.
anyDuplicated(abbrev_lookup$qpi_label_short)  # If data is good, should be zero duplicates found.
sort(unique(abbrev_lookup$qpi))

# All the years
names(lookup)  # cyear, qpi are lowercase 
sort(unique(lookup$qpi)) 

# List any differences between the real lookup and the new data
compare(sort(unique(abbrev_lookup$qpi)),
				sort(unique(new_data$qpi))) # ✔ No differences

#now try with the fake lookup, need abbreviate it too 

# test_false_lookup <-test_false_lookup %>% filter(cyear %in% new_years) #11 x 14
# sort(unique(test_false_lookup$qpi)) # note qpi 9 is absent, qpi 99 is added

# compare(sort(unique(test_false_lookup$qpi)),
# 				sort(unique(new_data$qpi)))  # result clearly shows difference in 2 qpis.

# More detailed check 
real_lookup_qpis <- sort(abbrev_lookup$qpi)
qpis_in_data <- sort(unique(new_data$qpi))
real_lookup_qpis %in% qpis_in_data  # Should all be TRUE if data is good 
# Run the line below to output any non-matching QPIs (ie should be any that were FALSE in the preceding statement). 
real_lookup_qpis[!real_lookup_qpis %in% qpis_in_data ]  # Test dataset should say "QPI 99: test qpi not in boxi"
qpis_in_data[!qpis_in_data %in% real_lookup_qpis ]  # Test dataset should produce this output - "QPI 9: First-line Chemotherapy"

# Check numerators - numerator should never be greater than the denominator
# ie cannot perform at over 100% performance.
new_data |> filter(numerator > denominator ) 

# check
test_new_data_names2 <- new_data |> names()
compare(test_new_data_names,test_new_data_names2)

test_c <-str_to_lower(test_new_data_names2)  # 28

# check
test_c %in% qpis_in_data  # 3 false
test_c[c(23, 27:28)]  # as expected

sum(!real_lookup_qpis[!test_c %in% real_lookup_qpis])  # 0 

# investigate 
compare(test_hbhosp_names, names(new_data), max_diffs = Inf)

# investigate 
compare(test_hbhosp_names,names(new_data), max_diffs = Inf) # order correct, now only need case change


# end code -----





