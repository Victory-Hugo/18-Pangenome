#!/bin/bash
# PGAP2 泛基因组分析脚本
# 此脚本包含运行 PGAP2 分析的命令和文档说明

################################################################################
# 输入文件要求（重要！）
################################################################################
# 1. 支持的文件格式：
#    - GFF 文件 (Prokka 输出格式或标准 GFF3 格式)
#    - FASTA 文件 (基因组序列，.fna/.fsa/.fasta 格式)
#    - GenBank 文件 (GBK/GBFF/GBF 格式)
#    - GFF + FASTA 组合文件 (需保持相同前缀)
#
# 2. 文件名规范：
#    - 同一菌株的不同文件必须使用相同前缀
#    - 示例：
#      正确：strain1.gbk, strain2.gff, strain2.fna
#      错误：strain1_gbk.gbk, strain2.gff, strain2_fasta.fna
#
# 3. 文件编码：
#    - 所有文件必须使用 UTF-8 编码
#    - 行终止符使用 Unix 格式 (LF)，避免使用 Windows 格式 (CRLF)
#
# 4. 输入目录结构：
#    - 所有文件直接放在输入目录下，不支持嵌套子目录
#    - 示例：
#      input/
#      ├── GCA_000007905.1.gbk
#      ├── GCA_000007905.1.fna
#      ├── GCA_000008525.1.gff
#      └── GCA_000008525.1.fna
#
# 5. 其他要求：
#    - FASTA 文件必须包含序列描述信息
#    - GFF 文件必须与对应的 FASTA 文件保持一致的序列 ID
#    - 建议使用 Prokka 生成的注释文件以获得最佳兼容性


################################################################################
# 参数配置（可根据需求修改）
################################################################################
INPUT_DIR="/mnt/c/Users/Administrator/Desktop/input"
OUTPUT_DIR="/mnt/c/Users/Administrator/Desktop/output"

# PGAP2 主要参数
THREADS=8               # 线程数
EVALUE=1e-05            # 比对 e-value 阈值
SENSITIVITY="strict"    # 聚类灵敏度 (soft/moderate/strict)
GCODE=11                # 遗传密码子表 (11 为细菌通用表)

################################################################################
# 主要分析命令
################################################################################

# 创建输出目录
mkdir -p $OUTPUT_DIR

# 1. 预处理：数据质量检查与可视化
echo "--- 运行预处理分析 ---"
pgap2 prep -i $INPUT_DIR \
           -o $OUTPUT_DIR/prep \
           -t $THREADS \
           --evalue $EVALUE \
           --gcode $GCODE

# 2. 主分析：同源基因识别与泛基因组构建
echo "--- 运行主分析 ---"
pgap2 main -i $INPUT_DIR \
           -o $OUTPUT_DIR/main \
           -t $THREADS \
           --evalue $EVALUE \
           --sensitivity $SENSITIVITY \
           --gcode $GCODE

# 3. 后处理：统计分析与可视化
echo "--- 运行统计分析 ---"
# 确保主分析生成了 PAV 文件
if [ -f "$OUTPUT_DIR/main/pgap2.partition.gene_content.pav" ]; then
    pgap2 post profile \
          --pav $OUTPUT_DIR/main/pgap2.partition.gene_content.pav \
          -o $OUTPUT_DIR/post \
          -t $THREADS
else
    echo "PAV 文件未找到，跳过统计分析"
fi

################################################################################
# 输出文件说明
################################################################################
echo "--- 分析完成 ---"
echo "主要输出文件位置："
echo "1. 预处理结果：$OUTPUT_DIR/prep/"
echo "   - pgap2.preprocess.html：交互式报告"
echo "   - preprocess.stat.tsv：数据质量统计"
echo "2. 主分析结果：$OUTPUT_DIR/main/"
echo "   - pgap2.partition.gene_content.pav：存在-缺失变异矩阵"
echo "   - pgap2.partition.gene_content.detail.tsv：详细分区结果"
echo "   - total.involved_annot.tsv：所有基因注释"
echo "3. 统计分析结果：$OUTPUT_DIR/post/"
echo "   - postprocess_profile.html：泛基因组统计报告"
echo "   - pgap2.postprocess_profile.pdf：矢量图报告"
echo "   - postprocess.rarefaction.tsv：稀疏性分析结果"
echo "   - postprocess.pan_group_stat.tsv：泛基因组分组统计"
