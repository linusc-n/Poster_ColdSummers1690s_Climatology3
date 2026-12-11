# A volcanic chill? Cold summer pulses of the 1690s

## Description
This is the code for plots to a posterpresentation in the climatology 3 lecture of the autumn semester 2026 at the University of Bern.

## Abstract
In the middle of the Little Ice Age, during the Late Maunder Minimum, cold summers plagued Europe with the 1690s being the coldest decade (Luterbacher et al., 2001). In various regions and countries, famines claimed thousands of lifes. A new dataset based on tree-ring analysis in Scotland found that this decade was the coldest in the last 800 years of the countrys history (Rydval et al., 2017, D'Arrigo et al. 2020). The cold summer temperatures are due to volcanic eruptions, of which one with a smaller impact happened in 1693 in Iceland, the Mount Heklas eruption, which affected Scotland and parts of Scandinavia on a rather local scale, and a second, much bigger eruption in the tropics, which remains unidentified, that caused rapid cooling on the whole northern hemisphere. The influence of the Summer Northern Atlantic Oscillation is assumed to be neglectable as the polarity of the index cannot be confidently defined.

## Authors
Gian Luca Eichmann (19-620-194)

Linus Nützi (22-100-275)

## About the Code

### READ
The first part of the code reads in packages and datafiles that are required and used for the analysis. A personal working directory to the data might have to be set if the code is not run via the same working directory as the one that the data is located in.

### PREPROCESS
Then the data is preprocessed by calculating summer means and setting indices, the reference period from 1721-1750 and coordinates for Europe and parts of the norhtern Atlantic (40°W-40°E, 35°N-82°N). For the reference period, we took the same period as D'Arrigo et al. (2020) did in their paper on the volcanic cold pulse.

#### Inputs
| Input | Description |
| --- | --- |
| f1 | read ModE-RA netcdf file for SLP |
| f2 | read ModE-RA netcdf file for temperature|
| predictors | read predictors from table from lecture|
| time | time as "months since 1421-01-15 00:00:00"  |
| lon | longitude from -180 (west) to 180 (east) |
| lat | latitude from -90 (southpole) to 90 (northpole) |


### PLOTS
For each plot, the content is defined in the heading. Anomalies were created by substracting the mean of the reference period from the decadal mean. Each plot uses the same variables as defined in the PREPROCESS section - if not defined otherwise for a given plot - but has to be run separatly. The order of the plots in the code is random and does not represent the storyline of our poster.

## Data
We used ModE-RA data for 2m temperature and sea level pressure as well as an additional txt-file with external forcing predictors for stratospheric aerosol by aerosol optical depth (AOD) that we received for the lecture.

## Figures
For the analysis, we looked at five figures, each showing a different aspect of the climatological conditions at the time.

### Temperature anomalies for summer months in Europe
This map shows the temperature anomalies for the months of June, July and August from 1690-1699.  The anomalies range from +1°C (reddish) to -1°C (blueish). The plot shows cold anomalies over Central and Western Europe as well as the British Islands. 

### SLP anomalies for summer months in Europe
The pressure anomalies map suggests a slightly positive SNAO, which not only contradicts with the climatological cold and wet conditions of the decade but also with other literature (D'Arrigo et al., 2020, Linderholm et al., 2009). Given that the scale is in Pascales and not hPa and the scale ranges from +150 Pa (brownish) to -150 Pa (purple), the anomalies are really weak. The dipolar SNAO structure is located very far north, so much so that the would-be Azore-High is not even over the Azores. The signal is therefore so weak and uncertain that it might be neglectable.

### Combined plot stratospheric AOD & Temperature on the northern hemisphere
This plot shows the absolute temperature timeseries in °C for the northern hemisphere from 1612-1711, which was the coldest century in Scottish History in the dataset of D'Arrigo et al. (2020). We combined it with the stratospheric AOD as to show the connection to temperature. The decade from 1690-1699 is highlighted. This plot shows the forcings of the Mount Hekla eruption in 1693 in Iceland, represented by a small increase in stratospheric AOD. This volcano is located in higher latitudes and therefore has a much smaller impact on the global energy budget as its emissions are equally widespread not distrubuted as a tropical eruption. However, there is still a slight dip in temperature registered after this eruption. The stronger cooling effect is due to the unidentified tropical eruption in 1695, which is the main trigger for the following cold pulse.

### Regression map stratospheric AOD x summer temperature in Europe
This plot shows how volcanic activity shown through the AOD affects temperatures across Europe. With an unidentified volcanic event occurring in the tropics in 1695, this explains the strong cold pulses in the years following the eruption (D'Arrgio et al., 2020). We chose the period of 1690-1699 as it not only includes the beginning of the coldest decade in the past 800 years for Scotland, but also the minor eruption in Iceland in 1693. We further focused our calculation on the months June, July and August to be able to compare our result with the SNAO. Seeing how Scotland was one of the regions most affected by the cold pulses, it is surprising that the regression coefficient is higher above Scandinavia and southern Italy. However, considering the presumed size of the unidentified eruption, the consistently low regression coefficient coupled with low temperatures seen across the NH in the summers of the 1690s affirm the theory of volcanic activity as a driver for the cold pulses (D'Arrigo et al., 2020).

### SNAO Index
For the calculation of the SNAO index, we enlarged the area of interest to 70°W-50°E and 25°N-75°N as to cover more of the area where SNAO occurs and which is typically affected by the phenomenon. The SNAO index was calculated as as the first principal component of the summer-mean SLP over the northern Atlantic. The columns are multiplied by sqrt(cos(latitude)) (wv), so that the PCA, which works on the covariance matrix, effectively weights grid cells by area. PC1 is taken as the SNAO index  and standardised to a mean 0 and standard deviation 1. Finally, as the sign of PC is arbitrary, it was adjusted 
so that a positive index corresponds to higher SLP over northwestern Europe. The plot shows positive anomalies during the 1690s with a tendency towards more a negative SNAO, the latter also being observed in other literature (D'Arrigo et al., 2020).

### Decomposition of temperature anomalies
To explain the temperature anomalies, we split them into contributions from volcanic forcing, SNAO, solar forcing, CO2 forcing and an unexplained remainder for internal variability. First, a weighted mean of JJA temperature is built, that then is regressed on SNAO, volcanic AOD, the previous year's AOD, solar and CO2 forcing. The regression is made using the whole pre-industrial period in the data, dating from 1421-1850, but is then multiplied with each coefficient by the respective predictor's 1690-1699 anomaly relative to 1721-1750. It shows, that most of the cooling is effectively due to the volcanic stratospheric AOD and that the influence of the other factors is indeed only very little.

## References
Brönnimann, S. (2015). Climatic Changes Since 1700 (Vol. 55). Springer. https://doi.org/10.1007/978-3-319-19042-6

D’Arrigo, R., Klinger, P., Newfield, T., Rydval, M., & Wilson, R. (2020). Complexity in crisis: The volcanic cold pulse of the 1690s and the consequences of Scotland’s failure to cope. Journal of Volcanology and Geothermal Research, 389, 106746. https://doi.org/10.1016/j.jvolgeores.2019.106746

Dawson, A. (2009). So Foul and Fair a Day: A History of Scotland's Weather and Climate. Birlinn. 

Linderholm, H. W., Folland, C. K., & Walther, A. (2009). A multicentury perspective on the summer North Atlantic Oscillation (SNAO) and drought in the eastern Atlantic Region. Journal of Quaternary Science, 24(5), 415–425. https://doi.org/10.1002/jqs.1261

Luterbacher, J., Rickli, R., Xoplaki, E., Tinguely, C., Beck, C., Pfister, C., & Wanner, H. (2001). The late maunder minimum (1675–1715) – a key period forStudying decadal scale climatic change in Europe. Climatic Change, 49(4), 441–462. https://doi.org/10.1023/a:1010667524422

Plummer, C. T., Curran, M. A. J., van Ommen, T. D., Rasmussen, S. O., Moy, A. D., Vance, T. R., Clausen, H. B., Vinther, B. M., & Mayewski, P. A. (2012). An independently dated 2000-yr volcanic record from Law Dome, East Antarctica, including a new perspective on the dating of the 1450s CE eruption of Kuwae, Vanuatu. Climate of the Past, 8(6), 1929–1940. https://doi.org/10.5194/cp-8-1929-2012

Rydval, M., Loader, N. J., Gunnarson, B. E., Druckenbrod, D. L., Linderholm, H. W., Moreton, S. G., Wood, C. V., & Wilson, R. (2017). Reconstructing 800 years of summer temperatures in Scotland from tree rings. Climate Dynamics, 49(9–10), 2951–2974. https://doi.org/10.1007/s00382-016-3478-8
Valler, V., Franke, J., Brugnara, Y., Samakinwa, E., Hand, R., Lundstad, E., Burgdorf, A.-M., Lipfert, L., Friedman, A. R., & Brönnimann, S. (2024). ModE-RA: A global monthly paleo-reanalysis of the modern era 1421 to 2008. Scientific Data, 11(1), 36. https://doi.org/10.1038/s41597-023-02733-8

## AI Usage
Claude was used for help in the understanding of data and for help with the coding of the combined temperature and stratospheric AOD plot and the SNAO index, the totalitiy of the decomposition of the temperature anomalies, as well as general error location and correction if it was not possible for us to do so on our own. 
