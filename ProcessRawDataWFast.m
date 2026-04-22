function [wavelengths, data, datan] = ProcessRawDataWFast(folder, file_name, concentrations)
    if nargin < 1
        folder = '.\raw_data';
        file_name = 'Best_cuvette_calcium_nitrate - Copy.xlsx';
    end
    if nargin < 3
        concentrations = {[10, 100, 200, 400]};
    end
%% setup
    waveCol = 2;
    dataCol1 = 3;
    dataCol2 = 4;
    dataCol3 = 5;
    dataCol4 = 6;
%% read and organize
    %Import the date. Note Metaspec by deafult has a 12 row header
    numdata = readmatrix(fullfile(folder, file_name), NumHeaderLines=12);

    %extract all the data from the importeed numeric data 
    wavelengths = numdata(:, waveCol);
    data1 = numdata(:, dataCol1);
    data2 = numdata(:, dataCol2);
    data3 = numdata(:, dataCol3);
    data4 = numdata(:, dataCol4);

    data1n = numdata(:, dataCol1);
    data2n = numdata(:, dataCol2);
    data3n = numdata(:, dataCol3);
    data4n = numdata(:, dataCol4);
    
    %Sometimes there is less that 4 columns of real data so validate the
    %data and apply wavelet denoising to make smoother, more obvious peaks
    colCount = length(concentrations{1});
    if colCount >=  1
        if isnan(data1(end)) 
            error('The data is corrupted') %very bad, col one is corrupted 
        else 
            data1 = wdenoise(data1);
            data = data1;
            datan = data1n;
        end
    end

    if colCount >=  2
        if isnan(data2(end))
            %very bad, col 2 is corrupted
            error('The data col 2 is corrupted') 
        else 
            data2 = wdenoise(data2);
            data = [data, data2];
            datan = [datan, data2n];
        end
    end

    if colCount >=  3
        if isnan(data3(end))
            %There is enough data to proceed, but let the user know
            warning('The data col 3 is corrupted')
        else 
            data3 = wdenoise(data3);
            data = [data, data3];
            datan = [datan, data3n];
        end
    end


    if colCount >=  4
        if isnan(data4(end)) 
            %There is enough data to proceed, but let the user know
            warning('The data col 4 is corrupted')
        else 
            data4 = wdenoise(data4);
            data = [data, data4];
            datan = [datan, data4n];
        end
    end
end