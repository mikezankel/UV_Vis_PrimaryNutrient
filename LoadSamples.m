con_Table = readtable("..\PPM_Targets.xlsx","Sheet","Sheet5",ReadRowNames=true)
sample_data = dictionary();
folderpath = '.\raw_data\best_cuvette';
rowNames = con_Table.Properties.RowNames
for row = 1:length(rowNames)
    rowName = string(rowNames(row))
    if "" ~= string(con_Table{rowName,"FileName"})
        [wavelengths, mdls, hasFit, data, raw] = ProcessRawDataW(folderpath, strcat(string(con_Table{rowName,"FileName"}),".xlsx"), {["A","B","C"]});
        result = ResultSet(wavelengths, raw, data, mdls, hasFit, {['C','A','B']});
        sample_data(rowName) = result;
    end
end