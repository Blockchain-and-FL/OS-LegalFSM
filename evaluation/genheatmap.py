import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

# # 设置中文字体和负号显示
# plt.rcParams['font.family'] = 'SimHei'
# plt.rcParams['axes.unicode_minus'] = False


plt.rcParams['font.family'] = 'Times New Roman'
plt.rcParams['axes.unicode_minus'] = False  # 正确显示负号


# 合同类型及对应的合同列表
contract_types = {
    "Cobrand Agreement": ["EdietsComInc", "LeadersonlineInc", "HealthcentralCom", "RandWorldwideInc"],
    "Cooperation Agreement": ["CHEETAHMOBILEINC", "IDREAMSKYTECHNOLOGYLTD", "STWRESOURCESHOLDINGCORP", "URSCORPNEW"],
    "Development Agreement": ["BIOAMBERINC", "ConformisInc", "EtonPharmaceuticalsInc", "FuelcellEnergyInc"],
    "Distributor Agreement": ["GentechHoldingsInc", "InnerscopeHearingTechnologiesInc", "WaterNowInc", "ENTERTAINMENTGAMINGASIAINC"],
    "License Agreement": ["CORIOINC", "CoherusBiosciencesInc", "NlsPharmaceuticsLtd", "TELKOMSALTD"],
    "Promotion Agreement": ["IMMUNOMEDICSINC", "KINGPHARMACEUTICALSINC", "LegacyEducationAllianceInc", "SigaTechnologiesInc"],
    "Service Agreement": ["ABILITYINC", "OPERALTD", "PFSFUNDS", "VitalibisInc"],
    "Supply Agreement": ["BIOFRONTERAAG", "INTERSECTENT", "ULTRAGENYXPHARMACEUTICALINC", "VAXCYTEINC"]
}

contract_types2 = {
    "CBA": ["EdietsComInc", "LeadersonlineInc", "HealthcentralCom", "RandWorldwideInc"],
    "CPA": ["CHEETAHMOBILEINC", "IDREAMSKYTECHNOLOGYLTD", "STWRESOURCESHOLDINGCORP", "URSCORPNEW"],
    "DEA": ["BIOAMBERINC", "ConformisInc", "EtonPharmaceuticalsInc", "FuelcellEnergyInc"],
    "DISA": ["GentechHoldingsInc", "InnerscopeHearingTechnologiesInc", "WaterNowInc", "ENTERTAINMENTGAMINGASIAINC"],
    "LA": ["CORIOINC", "CoherusBiosciencesInc", "NlsPharmaceuticsLtd", "TELKOMSALTD"],
    "PA": ["IMMUNOMEDICSINC", "KINGPHARMACEUTICALSINC", "LegacyEducationAllianceInc", "SigaTechnologiesInc"],
    "SERA": ["ABILITYINC", "OPERALTD", "PFSFUNDS", "VitalibisInc"],
    "SUPA": ["BIOFRONTERAAG", "INTERSECTENT", "ULTRAGENYXPHARMACEUTICALINC", "VAXCYTEINC"]
}

# 原始数据表头
models = ['GPT-4o', 'Gemini', 'LLaMA3']

# 构建原始数据字典
raw_data = {
    "Contracts": ["ABILITYINC", "BIOAMBERINC", "BIOFRONTERAAG", "CHEETAHMOBILEINC", "CORIOINC", "CoherusBiosciencesInc",
                  "ConformisInc", "ENTERTAINMENTGAMINGASIAINC", "EdietsComInc", "EtonPharmaceuticalsInc",
                  "FuelcellEnergyInc", "GentechHoldingsInc", "HealthcentralCom", "IDREAMSKYTECHNOLOGYLTD",
                  "IMMUNOMEDICSINC", "INTERSECTENT", "InnerscopeHearingTechnologiesInc", "KINGPHARMACEUTICALSINC",
                  "LeadersonlineInc", "LegacyEducationAllianceInc", "NlsPharmaceuticsLtd", "OPERALTD", "PFSFUNDS",
                  "RandWorldwideInc", "STWRESOURCESHOLDINGCORP", "SigaTechnologiesInc", "TELKOMSALTD",
                  "ULTRAGENYXPHARMACEUTICALINC", "URSCORPNEW", "VAXCYTEINC", "VitalibisInc", "WaterNowInc"],
    "GPT-4o": [0.9975364, 0.9979546, 0.99899733, 0.99776727, 0.9963732, 0.9999982, 0.99873316, 0.9960556, 0.9974233,
               0.9913329, 0.99829084, 0.9972838, 0.99902034, 0.99828905, 0.9957669, 0.998171, 0.99889743, 0.99944466,
               0.9991684, 0.9998801, 0.99831295, 0.99669546, 0.99989855, 0.99999994, 0.99830186, 0.99844986, 0.999781,
               0.9954831, 0.9940365, 0.9989443, 0.9958658, 0.9988117],
    "Gemini": [0.99934745, 1.0000002, 1, 0.99758303, 0.9999101, 0.998559, 1, 1.0000002, 0.99898255, 0.9971385,
               0.9991217, 0.9999664, 0.99670476, 1.0000002, 0.9991895, 0.99956816, 0.99888325, 0.9999684, 0.99877226,
               0.99903405, 0.99993944, 0.9981102, 0.9985254, 0.9989594, 1, 0.9999723, 0.99654245, 1, 0.9998809,
               0.999542, 0.99573183, 0.9994308],
    "LLaMA3": [0.99904466, 0.9914284, 0.99767494, 0.99607116, 0.99865687, 0.9981348, 0.99923706, 0.99848944, 0.99574256,
               0.9940771, 0.99719036, 0.99492353, 0.99574596, 0.9928462, 0.99742526, 0.99671024, 0.9987316, 0.99736315,
               0.99740946, 0.9964001, 0.9981895, 0.9979362, 0.99778306, 0.9970559, 0.9987354, 0.9953803, 0.99641573,
               0.9973376, 0.99446815, 0.99560976, 0.9962093, 0.99719894]
}

# 转换为DataFrame
df_raw = pd.DataFrame(raw_data)

# 初始化存储平均值的数据结构
avg_scores = {model: [] for model in models}
contract_type_list = list(contract_types2.keys())

for contract_type in contract_type_list:
    contracts = contract_types2[contract_type]
    for model in models:
        avg_score = df_raw[df_raw['Contracts'].isin(contracts)][model].mean()
        avg_scores[model].append(avg_score)

# 创建新的DataFrame以供绘图
df_avg = pd.DataFrame(avg_scores, index=contract_type_list)

# 设置图形大小并创建热力图
plt.figure(figsize=(10, 8))
sns.heatmap(df_avg, annot=True, cmap='coolwarm', fmt='.4f', linewidths=0.5, annot_kws={"size": 14})
plt.title(r"CodeBERTScore between $P_{\mathit{s}}$ and $P_{\mathit{g}}$", fontsize=16, pad=20)
# plt.title(r"$P_{\mathit{s}}$ 和 $P_{\mathit{g}}$ 之间的CodeBERTScore", fontsize=16, pad=20)
plt.xlabel("LLMs", fontsize=16, labelpad=10)
# plt.xlabel("Models", fontsize=16, labelpad=10)
plt.xticks(fontsize=14, rotation=45)
plt.yticks(fontsize=14, rotation=0)
plt.tight_layout()
plt.savefig('ContractType-AvgScores-heatmap-zn.png')
plt.show()