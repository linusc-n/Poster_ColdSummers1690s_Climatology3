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



######## Plots


##### Temperature Timeseries

###1 dimensional, monthly means, 1690-1700 #works
#Set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1690 & yrs_all <= 1700)
idx_nh <- which(lat >= 0)                            # Nordhemisphäre

#Select time and region: lon x lat_nh x 11 x 12
sel <- temp_3[ , idx_nh, idx_yrs, ]

#Mean lon und lat -> 11 x 12 (Jahr x Monat)
ts_mat <- apply(sel, c(3,4), mean)

# Timeseries: Jan 1690, Feb 1690, ..., Dec 1700
ts_vec <- as.vector(t(ts_mat))
time <- seq(1690, by = 1/12, length.out = length(ts_vec))

length(ts_vec)   # 132

#Convert to catholicism
ts_vec_celsius <- ts_vec-273.15

#Plot
plot(time, ts_vec_celsius, type = "l",
     main = "Monthly temperature means, northern hemisphere, 1690-1700",
     xlab = "Year", ylab = "Temperature °C")



###1 dimensional, summer means, 1600-1720 (maybe adjust for smaller timewindow) #works
#set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1600 & yrs_all <= 1720)
idx_nh <- which(lat >= 0)                            # Nordhemisphäre

#Select time and region
temp_sel <- temp_3[ , idx_nh, idx_yrs, ]

#Mean lon und lat / year x summer months(JJA)
ts_mat.jja <- apply(temp_sel[,,,6:8], c(3), mean)

# Timeseries 1600-1720
ts_vec.jja <- as.vector(t(ts_mat.jja))
time <- seq(1600, by = 1, length.out = length(ts_vec.jja))

length(ts_vec.jja)   # 121

#Convert to catholicism
ts_vec_celsius.jja <- ts_vec.jja-273.15

#Plot
plot(time, ts_vec_celsius.jja, type = "l",
     main = "Summer temperature means (JJA), northern hemisphere, 1600-1720",
     xlab = "Year", ylab = "Temperature °C")
abline(v = c(1690, 1700),lty=2, lwd=1, col='steelblue')
abline(v = 1695,lty=2, lwd=1, col='orange')



###1 dimensional timeseries, summer mean temperature, 1421-2008 #works
#Set index
idx_nh <- which(lat >= 0)                            # Nordhemisphäre

#Select time and region
temp_sel <- temp_3[ , idx_nh, , ]

#Mean lon und lat / year x summer months(JJA)
ts_mat.jja <- apply(temp_sel[,,,6:8], c(3), mean)

# Timeseries 1600-1720
ts_vec.jja <- as.vector(t(ts_mat.jja))
time <- seq(1421, by = 1, length.out = length(ts_vec.jja))

length(ts_vec.jja)   # 588

#Convert to catholicism
ts_vec_celsius.jja <- ts_vec.jja-273.15

#Plot
plot(time, ts_vec_celsius.jja, type = "l",
     main = "Summer temperature means (JJA), northern hemisphere, 1421-2008",
     xlab = "Year", ylab = "Temperature °C")
abline(v = c(1690, 1700),lty=2, lwd=1, col='steelblue')



###1 dimensional, summer means, 1690-1700, Scottland (~55°N-61°N, 2°W-9°W) #works
#set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1690 & yrs_all <= 1700)
idx_lon <- which(lon >= 2 & lon <= 9)
idx_lat <- which(lat >= 55 & lat <= 61)                            # Nordhemisphäre

#Select time and region
temp_sel <- temp_3[ idx_lon, idx_lat, idx_yrs, ]

#Mean lon und lat / year x summer months(JJA)
ts_mat.jja <- apply(temp_sel[,,,6:8], c(3), mean)

# Timeseries 1600-1720
ts_vec.jja <- as.vector(t(ts_mat.jja))
time <- seq(1690, by = 1, length.out = length(ts_vec.jja))

#Convert to catholicism
ts_vec_celsius.jja <- ts_vec.jja-273.15

#Plot
plot(time, ts_vec_celsius.jja, type = "l",
     main = "Summer temperature means (JJA), Scottland, 1690-1700",
     xlab = "Year", ylab = "Temperature °C")




##### Temperature anomalies summer months #works
### NH, 1651-1750, reference period: 1721-1750
#set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1695 & yrs_all <= 1704) # Nach belieben anpassen
idx_nh <- which(lat >= 0)
lat_nh <- lat[idx_nh]

#Select time and region
temp_4 <- temp_3[ , idx_nh, , ]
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
x <- lon
y <- rev(lat_nh)
z <- anom_ts_mat.jja[,rev(1:length(lat_nh))] ### error, indizierung ausserhalb grenzen

# plot
mycol <- c("blue4","blue2","cornflowerblue","cadetblue2","azure2","bisque1","burlywood1","brown1","brown3","darkred")

mylevs <- max(max(z),abs(min(z)))*(c(0:10)-5)/5
filled.contour(x, y, z, levels = mylevs, col = mycol, plot.title = title(main = "Summer temperature anomalies (JJA), northern hemisphere, 1695-1704, ref: 1721-1750", xlab = "Longitude", ylab = "Latitude"),
               plot.axes = {
                 axis(1, at = c(-180, -120, -60, 0, 60, 120, 180))
                 axis(2, at = c(0,15,30,45,60,75,90))
                 map("world", interior = FALSE, add = TRUE)
               }
)




######## Temperature Correlations Scottland (5°W, 60°N) #works

selyrs_temp <- which(yrs_all >= 1695 & yrs_all <= 1700)

### Coordinates gridcell
clon <- 355     #change manually
clon <- ifelse(clon > 180, clon -360, clon)
clat <- 60     #change manually

lon_index=which.min(abs(lon-clon))
lat_index=which.min(abs(lat-clat))

### selecting gridcell: 
temp.jja <- apply(temp_3[,,,6:8], c(1:3), mean)

location_temp <- temp.jja[lon_index,lat_index,selyrs_temp]
plotfield_temp <- apply(temp.jja[,,selyrs_temp],c(1,2),cor,location_temp)


###### Plotting
### Prepare plotting
x <- lon
y <- rev(lat)
z <- plotfield_temp[,rev(1:length(lat))]

### plot
mycol <- c("blue4","blue2","cornflowerblue","cadetblue2","azure2","bisque1","burlywood1","brown1","brown3","darkred")
mylevs <- max(max(z),abs(min(z)))*(c(0:10)-5)/5
filled.contour(x,y,z,levels=mylevs,col=mycol,plot.axes={map("world",interior=F,add=T)}, plot.title = title(main = "Temperature Correlation Scottland, Jun-Aug 1695-1700"))




######## Regression analysis volcanic forcing  #doesn't work; error (perfekte oder fastperfekte Multikollinearität)

### do new time axes (yr)
yr <- c(1690:1700)

### apply to predictors
selyrs_predictors <- predictors[predictors$YR %in% yr, 2:4]

### response:

# Add a column of ones to represent the intercept.
x <- as.matrix(cbind(1,selyrs_predictors))

#adjust dims
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1690 & yrs_all <= 1700)

y <- temp.jja[,,idx_yrs]

dim(temp.jja)
dim(y)
dim(x)

xm <- solve(t(x)%*%x)%*%t(x)  ###ERROR:Fehler in solve.default(t(x) %*% x) : 
#System ist für den Rechner singulär: reziproke Konditionszahl = 1.57048e-16
dim(xm)


#### regression
b <- apply(y, c(1:2), function(fy,fx) lm(fy~fx)$coef,as.matrix(selyrs_predictors))

b_tsi  <- b[2, , ]
b_co2  <- b[3, , ]
b_volc <- b[4, , ]

lat <- rev(lat) 
b <- b[ , , dim(b)[3]:1]


regmap <- function(field, idx_yrs, xm) {
  apply(field[ , , idx_yrs], c(1,2), "%*%", t(xm))
}
b_temp_jja  <- regmap(temp.jja, idx_yrs, xm)


### prepare plot
lon2 <- ifelse(lon > 180, lon - 360, lon)
ord  <- order(lon2)          # reorder longitude to rising values
lon2 <- lon2[ord]

plot_map <- function(b, k, main, lon, lat, ord, pal = "RdBu", rev = TRUE) {
  z <- b[k, ord, ]
  zmax   <- max(abs(z), na.rm = TRUE)
  mylevs <- seq(-zmax, zmax, length.out = 22)
  mycol  <- hcl.colors(21, pal, rev = rev)
  
  filled.contour(
    x = lon, y = lat, z = z,
    levels = mylevs, col = mycol,
    plot.title = title(main = main, xlab = "Longitude", ylab = "Latitude"),
    plot.axes  = {
      axis(1); axis(2)                      
      map("world", interior = FALSE, add = TRUE)
    }
  )
}

#plot
par(mfrow = c(2, 2))
plot_map(b_temp_jja, 4, "Temp ~ VOLC (JJA)", lon, lat)



####### VOLCANIC AEROSOL TIME SERIES (stratospheric AOD) (Claude)

### Extract variables from the predictors table
yr   <- predictors$YR
volc <- predictors$VOLC.AOD.        # check names(predictors) if this fails

### Create a time series object (annual resolution, 1421-2000)
volc_ts <- ts(volc, start = min(yr), end = max(yr), frequency = 1)

### Plot: full period
par(mar = c(4.5, 4.5, 3, 1))
plot(volc_ts, type = "h", lwd = 1.5, col = "firebrick",
     xlab = "Year", ylab = "Stratospheric AOD",
     main = "Volcanic aerosol forcing (1421-2000)",
     las = 1)
grid(col = "grey85")

### Highlight the 1690s
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
text(1694.5, par("usr")[4] * 0.95, "1690s", col = "royalblue4", cex = 0.9)

### Plot: zoom on 1650-1730 (for the poster)
idx <- yr >= 1650 & yr <= 1730
plot(yr[idx], volc[idx], type = "h", lwd = 3, col = "firebrick",
     xlab = "Year", ylab = "Stratospheric AOD",
     main = "Volcanic aerosol forcing around the 1690s", las = 1)
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
abline(h = 0, col = "grey40")
grid(col = "grey85")

### Quick check: largest eruptions in the record and in the 1690s
top <- predictors[order(-predictors$VOLC.AOD.), ][1:10, c("YR", "VOLC.AOD.")]
print(top)
print(predictors[predictors$YR >= 1690 & predictors$YR <= 1699, c("YR", "VOLC.AOD.")])




####### COMBINED PLOT: JJA temperature (left axis) + volcanic AOD (right axis)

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
     xlim = range(years),
     main = "Summer (JJA) temperature, northern hemisphere, vs. volcanic aerosols, 1612-1711")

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


legend("bottomleft", bty = "n", lwd = c(2, 3), col = c("black", "firebrick"),
       legend = c("JJA temperature", "Volcanic AOD"))
