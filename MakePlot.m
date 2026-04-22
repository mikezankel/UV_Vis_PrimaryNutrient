function f = MakePlot(substanceLocal, results)
    f = figure();
    hold on 
    legendBuilder = [];
    for index = 1:length(substanceLocal)
        substance = substanceLocal(index);
        try
            res = results(substance);
            res.plotModel(f);
            resConSet = res.concentrations;    
            conKeys = keys(resConSet);
            legendBuilder = [legendBuilder,...
                string(sprintf('%s %.0f PPM %s',substance, 100, conKeys(1)))];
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