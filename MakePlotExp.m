function f = MakePlotExp(substances, results, noisy)
% This function 
    if nargin < 3
        noisy = false; % Default value for noisy if not provided
    end
    f = figure();
    hold on 
    legendBuilder = [];
    for index = 1:length(substances)
        substance = substances(index);
        try
            res = results(substance);
            resConSet = res.concentrations;    
            conKeys = keys(resConSet);
            concentrations = resConSet(conKeys(1));
            concentrations = concentrations{1};
            for concentration = concentrations
            legendBuilder = [legendBuilder,...
                string(sprintf('%s %.0f PPM %s',substance, concentration, conKeys(1)))];
            end
            if noisy
                plot(res.wavelengths, res.noisyData);
            else
                plot(res.wavelengths, res.cleanedData);
            end
        catch ME
            substance
            ME.message
        end
    end
    xlabel("Wavelength (nm)")
    ylabel("Absorbance")
    legend(legendBuilder)
    hold off
end