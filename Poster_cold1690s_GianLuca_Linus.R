"""
Cold summers of 1690s
Poster Presentation, Climatology 3, HS26
Gian Luca Eichmann, Linus Nützi
11.12.2026
"""


library(ncdf4)
library(maps)
library(abind)
library(RColorBrewer)
install.packages("relaimpo")
library(relaimpo)
library(boot)
set.seed(1)

####### READ

#setwd("C:/Users/...")

### Read netcdf files 
f1 <- nc_open("ModE-RA_ensmean_slp_abs_1420-2009.nc")
f2 <- nc_open("ModE-RA_ensmean_temp2_abs_1420-2009.nc")
predictors <- read.table("exercise3_predictors.txt",header=TRUE)




####### PREPROCESS
### Read dimensions 
time <- f1$dim[[1]]$vals
lon <- f1$dim[[2]]$vals
lat <- f1$dim[[3]]$vals

### Set indices
yrs_all <- 1421:2008
idx_yrs <- which(yrs_all >= 1690 & yrs_all <= 1699)
idx_lat <- which(lat >= 35 & lat <= 82)
lat_eu <- lat[idx_lat]
idx_lon <- which(lon >= -40 & lon <= 40)
lon_eu <- lon[idx_lon]

### Read entire variables
slp <- ncvar_get(f1,varid="slp")
temp <- ncvar_get(f2, varid="temp2")

### Generate array, rearrange to lon, lat, year, mon
slp_2 <- array(slp,dim=c(length(lon),length(lat),12,length(time)/12))
temp_2 <- array(temp,dim=c(length(lon),length(lat),12,length(time)/12))

slp_3 <- aperm(slp_2,c(1,2,4,3))
temp_3 <- aperm(temp_2,c(1,2,4,3))

### Select time and region
temp_4 <- temp_3[idx_lon , idx_lat, , ]
temp_sel <- temp_4[ , , idx_yrs,]

slp_4 <- slp_3[idx_lon, idx_lat, , ]
slp_sel <- slp_4[ , , idx_yrs,]

### Mean summer months(JJA)
temp.jja <- apply(temp_4[,,,6:8], c(1:3), mean)
ts_mat.jja <- apply(temp_sel[,,,6:8], c(1:2), mean)

slp.jja <- apply(slp_4[,,,6:8], c(1:3), mean)
slp_mat.jja <- apply(slp_sel[,,,6:8], c(1:2), mean)

### Reference period
ref_per <- which(yrs_all >= 1721 & yrs_all <= 1750)
ref_temp <- apply(temp.jja[,,ref_per],c(1:2),mean)
ref_slp <- apply(slp.jja[,,ref_per],c(1:2),mean)

# Prepare cordinates
x <- lon_eu
y <- rev(lat_eu)




########## PLOTS #############################################################

####### Temperature anomalies for summer months in Europe

### Anomalies
anom_ts_mat.jja <- ts_mat.jja-ref_temp

### Prepare plot
z_anom_temp <- anom_ts_mat.jja[,rev(1:length(lat_eu))]

### Plot
pal_t <- colorRampPalette(c("blue4", "white", "darkred"))

mylevs <- max(max(z_anom_temp), abs(min(z_anom_temp))) * (c(0:10) - 5) / 5
filled.contour(x, y, z_anom_temp, levels = mylevs, col = pal_t(length(mylevs)-1),
               xlab = "Longitude", ylab = "Latitude",
               plot.axes = { axis(1); axis(2); map("world", add = TRUE) })




####### SLP anomalies for summer months in Europe

### Anomalies
anom_slp_mat.jja <- slp_mat.jja-ref_slp

### Prepare plot
z_anom_slp <- anom_slp_mat.jja[,rev(1:length(lat_eu))]

### Plot
pal_p <- colorRampPalette(c("purple4", "white", "saddlebrown"))

mylevs <- max(max(z_anom_slp), abs(min(z_anom_slp))) * (c(0:10) - 5) / 5
filled.contour(x, y, z_anom_slp, levels = mylevs, col = pal_p(length(mylevs)-1),
               xlab = "Longitude", ylab = "Latitude",
               plot.axes = { axis(1); axis(2); map("world", add = TRUE) })




####### Combined plot stratospheric AOD & Temperature, Northern Hemisphere, 1612-1711

### Adjust indices
idx_yrs_cen <- which(yrs_all >= 1612 & yrs_all <= 1711)
years <- yrs_all[idx_yrs_cen]
idx_nh <- which(lat >= 0)

### Summer mean temperature in °C
temp_sel_cen <- temp_3[ , idx_nh, idx_yrs_cen, ]
ts_jja <- apply(temp_sel_cen[,,,6:8], 3, mean) - 273.15

### Volcanic AOD for the same years
volc <- predictors$VOLC.AOD.[match(years, predictors$YR)]

### Plot
par(mar = c(5, 4.5, 4, 5))   # extra space on the right for the second axis

# Temperature on left axis
plot(years, ts_jja, type = "l", lwd = 2, col = "black",
     xlab = "", ylab = "Temperature (°C)", las = 1,
     xlim = range(years))

# Volcanic AOD on right axis
par(new = TRUE)
plot(years, volc, type = "h", lwd = 3, col = rgb(0.7, 0.1, 0.1, 0.6),
     axes = FALSE, xlab = "", ylab = "",
     ylim = c(0, max(volc) * 2.5), xlim = range(years))
axis(4, las = 1, col.axis = "firebrick", col = "firebrick")
mtext("Stratospheric AOD", side = 4, line = 3.5, col = "firebrick")

# Highlight the 1690s
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
text(1694.5, par("usr")[4] * 0.95, "1690s", col = "royalblue4", cex = 0.9)




####### Regression map stratospheric AOD x summer temperature in Europe

### Prepare regression
xp <- as.matrix(cbind(1,predictors[predictors[,1]>=start.yr&predictors[,1]<=end.yr,2:4]))
jja <- temp.jja[,,idx_yrs]

### Regression
b_jja <- apply(jja, c(1,2), function(fy) {lm(fy ~ xp[,2] + xp[,3] + xp[,4])$coefficients})

### Plot 
j <- 4 # volcanic activity
z_jja <- b_jja[j,,rev(1:length(lat_eu))]

mylevs_jja <- max(max(z_jja),abs(min(z_jja)))*(c(0:10)-5)/5
filled.contour(x,y,z_jja,levels=mylevs_jja,col = pal_t(length(mylevs)-1), key.title = mtext("Regression coefficient", las = 0, side = 4, line = 2.5, cex = 1.1),
               plot.axes = { axis(1); axis(2); map("world", add = TRUE) },
               xlab = "Longitude", ylab = "Latitude")




####### SNAO Index

### Set index
snao_x <- which(lon >= -70 & lon <= 50)
snao_y <- which(lat >= 25 & lat <= 70)

### SNAO index as PC1 of JJA SLP
slp_snao.jja <- apply(slp_3[, , , 6:8], c(1, 2, 3), mean)

X  <- t(matrix(slp_snao.jja[snao_x, snao_y, ], ncol = length(yrs_all)))
wv <- rep(sqrt(cos(lat[snao_y] * pi / 180)), each = length(snao_x))
pca  <- prcomp(sweep(scale(X, scale = FALSE), 2, wv, "*"))
snao <- as.numeric(scale(pca$x[, 1]))
print(summary(pca)$importance[, 1:3])

### Fix sign
nw_x <- which(lon >= -10 & lon <= 20); nw_y <- which(lat >= 50 & lat <= 65)
slp_nw <- apply(slp_snao.jja[nw_x, nw_y, ], 3, mean)
if (cor(snao, slp_nw) < 0) snao <- -snao

### Plot
plot(yrs_all, snao, type = "l", xlab = "Year", ylab = "SNAO index (SD)", xlim = c(1612, 1711))
abline(h = 0, col = "grey50")

# Highlight the 1690s
rect(1690, par("usr")[3], 1699, par("usr")[4],
     col = rgb(0.2, 0.4, 0.9, 0.15), border = NA)
text(1694.5, par("usr")[4] * 0.95, "1690s", col = "royalblue4", cex = 0.9)




####### Decomposition of temperature anomalies

stopifnot(exists("temp.jja"), exists("snao"), ncol(predictors) == 4,
          dim(temp.jja)[3] == length(yrs_all), length(snao) == length(yrs_all))
names(predictors) <- c("YR", "TSI", "CO2", "VOLC")   # replaces the auto-generated names

### Europe-mean JJA temperature (cos-lat weighted), degC
w    <- cos(lat_eu * pi / 180)
Tjja <- apply(temp.jja, 3, function(m) sum(sweep(m, 2, w, "*")) / (nrow(m) * sum(w))) - 273.15

### Predictor table (VOLC also lagged by one year)
d_all <- data.frame(year = yrs_all, Tjja = Tjja, SNAO = snao,
                    VOLC = predictors$VOLC[match(yrs_all, predictors$YR)],
                    TSI  = predictors$TSI [match(yrs_all, predictors$YR)],
                    CO2  = predictors$CO2 [match(yrs_all, predictors$YR)])
d_all$VOLC1 <- c(NA, head(d_all$VOLC, -1))
d <- na.omit(d_all[d_all$year <= 1850, ])

### Regression on the full pre-1851 period
vars <- c("SNAO", "VOLC", "VOLC1", "TSI", "CO2")
fit  <- lm(reformulate(vars, "Tjja"), data = d)
print(summary(fit))

### Decompose the 1690-1699 anomaly (relative to 1721-1750)
per <- d$year %in% 1690:1699
ref <- d$year %in% 1721:1750
dX  <- colMeans(d[per, vars]) - colMeans(d[ref, vars])   # predictor anomalies
contrib <- coef(fit)[vars] * dX                          # degC per predictor
obs     <- mean(d$Tjja[per]) - mean(d$Tjja[ref])         # observed anomaly

parts <- c(SNAO        = contrib[["SNAO"]],
           Volcanic    = contrib[["VOLC"]] + contrib[["VOLC1"]],
           Solar_CO2   = contrib[["TSI"]] + contrib[["CO2"]],
           Unexplained = obs - sum(contrib))
res <- c(parts, Observed = obs)
print(round(rbind(degC = res, share_pct = 100 * res / obs), 3))

### Uncertainty: moving-block bootstrap of the contributions (10-year blocks)
stat <- function(x) coef(lm(reformulate(vars, "Tjja"), data = as.data.frame(x)))[vars] * dX
bt   <- tsboot(d[, c("Tjja", vars)], stat, R = 1000, l = 10, sim = "fixed")
colnames(bt$t) <- vars
q <- c(0.05, 0.5, 0.95)
print(round(rbind(SNAO      = quantile(bt$t[, "SNAO"], q),
                  Volcanic  = quantile(bt$t[, "VOLC"] + bt$t[, "VOLC1"], q),
                  Solar_CO2 = quantile(bt$t[, "TSI"] + bt$t[, "CO2"], q)), 3))

### Plot
barplot(res, col = c("royalblue4", "firebrick", "goldenrod", "grey70", "black"), las = 1,
        ylab = "JJA temperature anomaly (degC)",
        main = "Europe, 1690-1699 relative to 1721-1750")
abline(h = 0)
