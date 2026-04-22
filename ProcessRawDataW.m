function [wavelengths, mdls, islinear, data, datan] = ProcessRawDataW(folder, file_name, concentrations, rThreshold, fig)
    desired_LLw = 4;
    desired_FS = 18;
    % Get Current Line Weight, then change to desired
    default_LLW = get(groot, 'defaultLineLineWidth');
    set(groot, 'defaultLineLineWidth', desired_LLw);
    default_AFS = get(groot, 'defaultAxesFontSize');
    default_TFS = get(groot, 'defaultTextFontSize');
    default_LFS = get(groot, 'defaultLegendFontSize');
    default_TFM = get(groot, 'defaultTextFontSizeMode');
    default_LFM = get(groot, 'defaultLegendFontSizeMode');
    set(groot, ...
        'defaultAxesFontSize',desired_FS, ...
        'defaultTextFontSize',desired_FS, ...
        'defaultTextFontSizeMode','manual', ...
        'defaultLegendFontSize',desired_FS, ...
        'defaultLegendFontSizeMode','manual' ...
        )
    if nargin < 1
        folder = '.\raw_data';
        file_name = 'Best_cuvette_calcium_nitrate - Copy.xlsx';
        file_name = 'Best_Cuvette_Potassium_Chloride_19_150_300_Cleaned.xlsx'
    end
    if nargin < 3
        concentrations = {[10, 100, 200, 400]};
        concentrations = {sort([329.8433453, 163.6515576, 19.90083502])};
    end
    if nargin < 4
        rThreshold = 0.9;
    end
    if nargin < 5
        fig = figure();
    end
%% setup
    waveCol = 2;
    dataCol1 = 3;
    dataCol2 = 4;
    dataCol3 = 5;
    dataCol4 = 6;
%% read and organize
    numdata = readmatrix(fullfile(folder, file_name), NumHeaderLines=12);
    file_name = char(file_name);
    file_name = file_name(1:end-4);
    wavelengths = numdata(:, waveCol);
    data1 = numdata(:, dataCol1);
    data2 = numdata(:, dataCol2);
    data3 = numdata(:, dataCol3);
    data4 = numdata(:, dataCol4);

    data1n = numdata(:, dataCol1);
    data2n = numdata(:, dataCol2);
    data3n = numdata(:, dataCol3);
    data4n = numdata(:, dataCol4);

    colCount = length(concentrations{1});
    realColCount = 0;
    if colCount >=  1
        if isnan(data1(end)) 
            error('The data is corrupted')
        else 
            realColCount = 1;
            data1 = wdenoise(data1);
            data = data1;
            datan = data1n;
        end
    end

    if colCount >=  2
        if isnan(data2(end))
            warning('The data col 2 is corrupted')
        else 
            realColCount = 2;
            data2 = wdenoise(data2);
            data = [data, data2];
            datan = [datan, data2n];
        end
    end

    if colCount >=  3
        if isnan(data3(end))
            warning('The data col 3 is corrupted')
        else 
            realColCount = 3;
            data3 = wdenoise(data3);
            data = [data, data3];
            datan = [datan, data3n];
        end
    end


    if colCount >=  4
        if isnan(data4(end)) 
            warning('The data col 4 is corrupted')
            level = 1
        else 
            realColCount = 4;
            data4 = wdenoise(data4);
            data = [data, data4];
            datan = [datan, data4n];
        end
    end


%% Fit
    concentrationsLocal = concentrations{1};
    mdls = {};
    islinear = ones(length(wavelengths));
    plotModel = true;
    if isnumeric(concentrationsLocal(1))
        for index = 1:length(wavelengths)
            dataLocal =  data(index, :);
            mdl = fitlm(concentrationsLocal(1:realColCount),dataLocal);
            if mdl.Rsquared.ordinary > rThreshold
                mdls{index} = mdl;
            else
                islinear(index) = 0;
                mdls{index} = median(dataLocal);
            end
        end
    else
        for index = 1:length(wavelengths)
            dataLocal =  data(index, :);   
            mdls{index} = median(dataLocal);
        end
        plotModel =  false;
    end

%% Plot Data
    f = figure(fig);
    hold on 
    plot(wavelengths, data)
    res = [];
    if plotModel
        for index2 = 1:length(wavelengths)
            if islinear(index2)
                res(index2) = predict(mdls{index2}, 100);
            else
                res(index2) = mdls{index2};
            end
        end
        plot(wavelengths, res)
    end
    outpath = fullfile(folder, 'images');
    MakeDirIfNeeded(outpath)
    if isnumeric(concentrationsLocal)
        legend([string(round(concentrationsLocal, 2,"significant")),"fit"])
    else
        legend([string(concentrationsLocal),"fit"])
    end
    xlabel('wavelength (nm)')
    ylabel('Absorbance')
    exportgraphics(f, fullfile(outpath, strcat(file_name,'.emf')), 'ContentType', 'vector');
    ylim_curr = ylim();
    ylim([max(-0.2, ylim_curr(1)), min(max(0.2, ylim_curr(1) + 0.1), ylim_curr(2))]);
    outpath = fullfile(outpath, 'zoom');
    MakeDirIfNeeded(outpath);
    exportgraphics(f, fullfile(outpath, strcat('zoom_', file_name,'.emf')), 'ContentType', 'vector')
    hold off
    close(f)

    set(groot, 'defaultLineLineWidth', default_LLW);
    set(groot, ...
        'defaultAxesFontSize',default_AFS, ...
        'defaultTextFontSize',default_TFS, ...
        'defaultTextFontSizeMode',default_TFM, ...
        'defaultLegendFontSize',default_LFS, ...
        'defaultLegendFontSizeMode',default_LFM ...
        )
end