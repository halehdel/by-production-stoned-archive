# -*- coding: utf-8 -*-
"""
Created on Thu Dec  8 00:13:55 2022

@author: haleh
"""
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns 
df1=pd.read_csv('C_result.csv')
df2=pd.read_csv('NC_result.csv')

plt.figure(figsize=(12,6))
colors=["turquoise","tomato"]
sns.boxplot(x= df1.Year , y= df1.measure,width=.8, hue=df1.technology,showfliers = False ,showmeans=True,
            meanprops={"marker": "+","markeredgecolor": "black","markersize": "10"},palette= colors)
plt.legend(loc=8,fontsize=12)
plt.show()
plt.savefig('save_as_a_png.png')

plt.figure(figsize=(12,6))
colors=["turquoise","tomato"]
sns.boxplot(x= df2.Year , y= df2.measure, width=.8, hue=df2.technology,showfliers = False,showmeans=True,
             meanprops={"marker": "+","markeredgecolor": "black","markersize": "10"},palette= colors)
plt.legend(loc=8,fontsize=12)
plt.show()
plt.savefig('save_as_a_png.png')
