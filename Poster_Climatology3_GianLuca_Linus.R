"""
Cold summers of 1690s
Poster Presentation, Climatology 3, HS26
Gian Luca Eichmann, Linus Nützi
07.12.2026
"""

setwd("C:/Users/linus/OneDrive/Desktop/Uni/HS26/Geographie/Klima 3/Data/")

library(ncdf4)
library(maps)
library(abind)


####### READ
### Read netcdf files 
f1 <- nc_open("ModE-RA_ensmean_slp_abs_1420-2009.nc")
f2 <- nc_open("ModE-RA_ensmean_temp2_abs_1420-2009.nc")
f3 <- nc_open("ModE-RA_ensmean_totprec_abs_1420-2009.nc")
predictors <- read.table("exercise3_predictors.txt",header=TRUE)


####### PREPROCESS
### read dimensions 
time <- f1$dim[[1]]$vals
lon <- f1$dim[[2]]$vals
lat <- f1$dim[[3]]$vals

### read entire variables
slp <- ncvar_get(f1,varid="slp")
temp <- ncvar_get(f2, varid="temp2")
totprec <- ncvar_get(f3, varid="totprec")

### generate array: lon, lat, year, mon
slp_2 <- array(slp,dim=c(length(lon),length(lat),12,length(time)/12))
temp_2 <- array(temp,dim=c(length(lon),length(lat),12,length(time)/12))
totprec_2 <- array(totprec,dim=c(length(lon),length(lat),12,length(time)/12))

slp_3 <- aperm(slp_2,c(1,2,4,3))
temp_3 <- aperm(temp_2,c(1,2,4,3))
totprec_3 <- aperm(totprec_2,c(1,2,4,3))

### create summer (June-Aug) mean values #Which months?
slp.jja <- apply(slp_3[,,,6:8],c(1:3),mean)
temp.jja <- apply(temp_3[,,,6:8],c(1:3),mean)
totprec.jja <- apply(totprec_3[,,,6:8],c(1:3),mean)



######## Plotting


##### Temperature anomalies summer months #used
### EU, 1690-1699, reference period: 1721-1750
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1695 & yrs_all <= 1704) # Nach belieben anpassen
idx_lat <- which(lat >= 35 & lat <= 82)
lat_eu <- lat[idx_lat]
idx_lon <- which(lon >= -40 & lon <= 40)
lon_eu <- lon[idx_lon]

#Select time and region
temp_4 <- temp_3[idx_lon , idx_lat, , ]
temp_sel <- temp_4[ , , idx_yrs,]


#Mean summer months(JJA)
temp.jja <- apply(temp_4[,,,6:8], c(1:3), mean)
ts_mat.jja <- apply(temp_sel[,,,6:8], c(1:2), mean)


#reference period
ref_per <- which(yrs_all >= 1721 & yrs_all <= 1750)  #nach belieben anpassen
ref_temp <- apply(temp.jja[,,ref_per],c(1:2),mean)

#anomalies
anom_ts_mat.jja <- ts_mat.jja-ref_temp

#prep plot
x <- lon_eu
y <- rev(lat_eu)
z <- anom_ts_mat.jja[,rev(1:length(lat_eu))] ### error, indizierung ausserhalb grenzen

#plot
pal_t <- colorRampPalette(c("blue4", "white", "darkred"))

mylevs <- max(max(z), abs(min(z))) * (c(0:10) - 5) / 5
filled.contour(x, y, z, levels = mylevs, col = pal_t(length(mylevs)-1),
               xlab = "Longitude", ylab = "Latitude",
               plot.axes = { axis(1); axis(2); map("world", add = TRUE) })



######## SLP anomalies 1695
### EU, 1690-1699, reference period: 1721-1750
#set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1690 & yrs_all <= 1699) # Nach belieben anpassen
idx_lat <- which(lat >= 35 & lat <= 82)
lat_eu <- lat[idx_lat]
idx_lon <- which(lon >= -40 & lon <= 40)
lon_eu <- lon[idx_lon]

#Select time and region
slp_4 <- slp_3[idx_lon, idx_lat, , ]
slp_sel <- slp_4[ , , idx_yrs,]

#Mean summer months(JJA)
slp.jja <- apply(slp_4[,,,6:8], c(1:3), mean)
slp_mat.jja <- apply(slp_sel[,,,6:8], c(1:2), mean)


#reference period
ref_per <- which(yrs_all >= 1721 & yrs_all <= 1750)  #nach belieben anpassen
ref_slp <- apply(slp.jja[,,ref_per],c(1:2),mean)

#anomalies
anom_slp_mat.jja <- slp_mat.jja-ref_slp

#prep plot
x <- lon_eu
y <- rev(lat_eu)
z <- anom_slp_mat.jja[,rev(1:length(lat_eu))]


#plot
pal_p <- colorRampPalette(c("purple4", "white", "saddlebrown"))

mylevs <- max(max(z), abs(min(z))) * (c(0:10) - 5) / 5
filled.contour(x, y, z, levels = mylevs, col = pal_p(length(mylevs)-1),
               xlab = "Longitude", ylab = "Latitude",
               plot.axes = { axis(1); axis(2); map("world", add = TRUE) })




####### VOLCANIC AEROSOL TIME SERIES (stratospheric AOD), COMBINED PLOT (Claude)
### Summer mean temperature, NH, 1612-1711
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1612 & yrs_all <= 1711)
idx_nh  <- which(lat >= 0)

temp_sel   <- temp_3[ , idx_nh, idx_yrs, ]
ts_jja     <- apply(temp_sel[,,,6:8], 3, mean) - 273.15   # one value per year, in °C
years      <- yrs_all[idx_yrs]                              # 1612...1711

### Volcanic AOD for the same years
volc <- predictors$VOLC.AOD.[match(years, predictors$YR)]

### Plot
par(mar = c(5, 4.5, 4, 5))   # extra space on the right for the second axis


# 1) Temperature on top, left axis
plot(years, ts_jja, type = "l", lwd = 2, col = "black",
     xlab = "", ylab = "Temperature (°C)", las = 1,
     xlim = range(years))

# 2) Volcanic AOD first (bars in the front), right axis
#    ylim upper bound is enlarged so the bars stay in the lower part of the plot
par(new = TRUE)
plot(years, volc, type = "h", lwd = 3, col = rgb(0.7, 0.1, 0.1, 0.6),
     axes = FALSE, xlab = "", ylab = "",
     ylim = c(0, max(volc) * 2.5), xlim = range(years))
axis(4, las = 1, col.axis = "firebrick", col = "firebrick")
mtext("Stratospheric AOD", side = 4, line = 3.5, col = "firebrick")


# # 2) Temperature on top, left axis
# par(new = TRUE)
# plot(years, ts_jja, type = "l", lwd = 2, col = "black",
#     xlab = "Year", ylab = "Temperature (°C)", las = 1,
#     xlim = range(years),
#     main = "Summer (JJA) temperature, northern hemisphere, vs. volcanic aerosols, 1612-1711")


# 3) Highlight the 1690s
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
text(1694.5, par("usr")[4] * 0.95, "1690s", col = "royalblue4", cex = 0.9)




########## crazy analysis (inkl. SNAO Index)

####### 0) SETUP (assumes your preprocessing script has been run) ##############
install.packages("relaimpo")

library(ncdf4); library(maps); library(abind)
library(relaimpo); library(boot)
set.seed(1)

yrs <- 1421:2008
stopifnot(dim(temp_3)[3]    == length(yrs),
          dim(slp_3)[3]     == length(yrs),
          dim(totprec_3)[3] == length(yrs),
          all(c("YR", "TSI.W.m2.", "VOLC.AOD.") %in% names(predictors)))
print(ncatt_get(f3, "totprec", "units")$value)   # expect "kg m-2 s-1" (conversion below assumes this)

lon180 <- ifelse(lon > 180, lon - 360, lon)

### Domains
# SNAO index: North Atlantic / Europe (cannot be shrunk to the European box)
snao_x <- which(lon180 >= -70 & lon180 <= 50)
snao_y <- which(lat >= 25 & lat <= 70)
# Analysis region: Europe, -30 to 40 E, 35 to 72 N (sorted ascending for plotting)
eu_x <- which(lon180 >= -30 & lon180 <= 40); eu_x <- eu_x[order(lon180[eu_x])]
eu_y <- which(lat >= 35 & lat <= 72);        eu_y <- eu_y[order(lat[eu_y])]
lon_eu <- lon180[eu_x]
lat_eu <- lat[eu_y]
w_eu   <- cos(lat_eu * pi / 180)

####### 1) SNAO INDEX = PC1 of JJA SLP #########################################
slp_jja <- apply(slp_3[, , , 6:8], c(1, 2, 3), mean)           # lon x lat x year

X  <- t(matrix(slp_jja[snao_x, snao_y, ], ncol = length(yrs))) # year x gridpoint
wv <- rep(sqrt(cos(lat[snao_y] * pi / 180)), each = length(snao_x))
pca  <- prcomp(sweep(scale(X, scale = FALSE), 2, wv, "*"))
snao <- as.numeric(scale(pca$x[, 1]))
print(summary(pca)$importance[, 1:3])                          # variance explained by PC1-3

# Fix the sign using pressure only (not temperature/precip, to avoid circularity):
# convention here: positive SNAO = higher SLP over NW Europe (anticyclonic)
nw_x <- which(lon180 >= -10 & lon180 <= 20); nw_y <- which(lat >= 50 & lat <= 65)
slp_nw <- apply(slp_jja[nw_x, nw_y, ], 3, mean)
if (cor(snao, slp_nw) < 0) snao <- -snao


### plotting SNAO index
plot(yrs, snao, type = "l", xlab = "Year", ylab = "SNAO index (SD)", xlim = c(1612, 1711))
abline(h = 0, col = "grey50")
# Highlight the 1690s
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
text(1694.5, par("usr")[4] * 0.95, "1690s", col = "royalblue4", cex = 0.9)