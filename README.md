# The Role of Brazilian Institutions in Monitoring Brazilian Crops Using Synthetic Aperture Radar
### Ana Larissa R. Freitas and Fábio Furlan Gama
Data and code for a bibliometric review of radar applications in Brazilian crops as part of the paper at the Science & Technology Journals - S&TJ (ISSN: 0104-1096)
https://doi.org/10.35977/0104-1096.cct2026.v43.28285

## Abstract
Brazil has established itself as a major global agricultural producer, significantly increasing productivity through the adoption of advanced technologies and sustainable farming practices. In tropical regions such as Brazil, Synthetic Aperture Radar (SAR) has emerged as a valuable solution for overcoming persistent cloud cover during critical agricultural periods. Especially due its capability of acquiring images under diverse weather conditions and independently of solar illumination. This review synthesizes the contributions of Brazilian institutions to SAR-based crop monitoring over the past decades. We begin with a bibliometric characterization of the scientific literature and subsequently categorize the studies into key thematic areas, including crop characterization and discrimination, machine learning approaches, optical data gap-filling, multi-sensor integration, Unmanned Aerial Vehicle (UAV)-based SAR applications, and crop biophysical parameter estimation. Although substantial progress has been achieved since the launch of open-access Sentinel-1 SAR mission, important research gaps remain. We conclude by discussing recent advances, current limitations, and future opportunities for SAR-based crop monitoring to support sustainable agricultural development in Brazil.

## Application
We initially conducted an online bibliographic search in the Web of Science (WoS) and Scopus databases, accessed through the Periódicos CAPES portal, using equivalent topic-based queries in both platforms. In Scopus,  the search was performed using TITLE-ABS-KEY (crop) AND TITLE-ABS-KEY (radar); in WoS the equivalent optic field was used. This search retrieved 6,009 records from WoS and 4,068 records from Scopus (Figure 2). To focus on studies involving Brazilian institutions, the records were subsequently filtered by author affiliation country (Brazil) in both databases, resulting in 121 records in WoS and 83 in Scopus. The records from both databases were then normalized and merged, yielding 149 unique documents after duplicate removal. During the screening phase, exclusion criteria related to document type, study location, and thematic relevance were applied, resulting in a final dataset of 30 articles included in the analysis.
<img width="4614" height="1634" alt="Revisão_20260714_184705_0000" src="https://github.com/user-attachments/assets/62533228-40b3-4012-b835-38dc6301e0f0" />

## Data Manipulation and Visualization
The processing and synthesis of the retrieved literature were conducted using the R programming language through a customized workflow for bibliometric and spatial analyses. The analytical workflow was designed to integrate descriptive bibliometric indicators, allowing a comprehensive characterization of the scientific development of SAR applications in Brazilian agriculture. The selected indicators included annual scientific production, citation dynamics, reference growth, keyword frequency, author and institutional leadership and networks, and the geographical distribution of study areas. These complementary indicators are widely adopted in bibliometric studies because they jointly describe the temporal evolution of a research field, its intellectual structure, collaboration patterns, thematic development, and spatial coverage, providing a multidimensional perspective of scientific activity (Donthu et al., 2021; Zupic & Čater, 2015).

Data manipulation and cleaning were performed using the tidyverse ecosystem, primarily leveraging the dplyr, tidyr, and stringr packages for data organization, string normalization, and categorical grouping. Temporal indicators, annual publication, citation dynamics, cumulative citations, and reference trends, were computed using lubridate and custom scripts. Thematic evolution was investigated through keyword frequency analyses using the tidytext package, allowing the identification of the most recurrent research themes and their relative prominence in SAR-based agricultural monitoring literature.

Collaboration patterns were explored through authorship and institutional co-occurrence networks generated using the igraph and ggraph packages. Network topology and force-directed layouts were adopted to identify collaboration clusters, highly connected authors and institutions, and the evolution of research partnerships over time, identifying hubs. 

Finally, the geographical distribution of study sites was assessed by integrating article metadata with official Brazilian administrative boundaries obtained through the geobr and handled as simple features (sf) packages. This approach enabled the spatial visualization of the temporal expansion of SAR-based agricultural studies across Brazilian states. All maps and figures were produced using ggplot2 and ggspatial packages, ensuring consistent and reproducible visualizations.

## Bibliometric Results
#### Results obtained from the data and code available here.

* Top journals
<img width="1000" height="469" alt="figure_4" src="https://github.com/user-attachments/assets/dbbebafb-d71f-4252-9b3a-0509ad330977" />

* Ranking of leading institutions
<img width="1348" height="500" alt="figure_5" src="https://github.com/user-attachments/assets/a2ae3565-5b19-489e-a5c2-c2773d2a875a" />

* Institutional collaboration network
<img width="1266" height="799" alt="plot_zoom_png (1)" src="https://github.com/user-attachments/assets/cb8a2dee-a82b-4f90-bd21-8089eac70d92" />

* Author collaboration network - Phase 1
<img width="582" height="807" alt="17844135117602722663234699830903" src="https://github.com/user-attachments/assets/acb234e3-5430-426d-9f0e-01d771906814" />

* Author collaboration network - Phase 2
<img width="1231" height="847" alt="17844140548461280462135632479816" src="https://github.com/user-attachments/assets/ba81c361-8f57-4193-8c67-cf7baadcaae6" />

* Keyword cloud
<img width="961" height="486" alt="figure_8" src="https://github.com/user-attachments/assets/d96fdd8d-3d01-4587-a90f-de32d531df27" />

* Spatial distribution of study areas over Brazil
<img width="939" height="546" alt="17844141881581907340613989220087" src="https://github.com/user-attachments/assets/f09d28d6-4aba-4863-8584-f30e178a4274" />


## References
- Donthu, N., Kumar, S., Mukherjee, D., Pandey, N., Lim, W. M. (2021). How to conduct a bibliometric analysis: An overview and guidelines. Journal of Business Research, 133, 285–296.
- Zupic, I., & Čater, T. (2015). Bibliometric Methods in Management and Organization. Organizational Research Methods, 18(3), 429–472.

## Acknowledgments
This study was partially financed by the Coordenação de Aperfeiçoamento de Pessoal de Nível Superior (CAPES), Brazil, Finance Code 001, grants # 88887.948252/2024-00 and 88881.219564/2025-01. We thank the “Programa Base de Informações Georreferenciadas” (BIG) and “Projeto Brazil Data Cube” (BDC) at INPE for the computational infrastructure.
