# Period Analysis Improvements

## Code Structure

### Strategy Pattern for Period Analysis
- Base abstract class `BasePeriodAnalyzer` defines the interface
- Concrete implementations:
  - `FFTAnalyzer`: Fast Fourier Transform based analysis
  - `MUSICAnalyzer`: Multiple Signal Classification algorithm
- Factory class `PeriodAnalyzerFactory` for creating analyzer instances

### Unified Sampling Control
The system now uses a unified approach to control data sampling at both input and output stages:

1. **Input Stage (Data Reduction)**
   - Controlled by `input_max_points` parameter
   - When data points exceed this limit, signal is downsampled using scipy's `decimate`
   - Downsampling factor is automatically calculated as power of 2
   - Example: 3654 points → 1827 points (factor of 2)
   - Preserves signal characteristics while reducing computation load

2. **Output Stage (Resolution Enhancement)**
   - Controlled by `output_resolution_factor` parameter
   - Increases frequency resolution for better peak detection
   - FFT: Zero-padding to increase FFT points
   - MUSIC: Higher resolution frequency grid
   - Example: factor of 4 means 4x more frequency points

3. **Configuration**
   ```python
   sampling_config = {
       'input_max_points': 1000,      # Optional downsampling
       'output_resolution_factor': 4   # Resolution enhancement
   }
   ```

4. **Command Line Interface**
   ```bash
   # No downsampling, 4x resolution
   analyze_sun_transit_period.py --output-resolution-factor 4

   # With downsampling, 20x resolution
   analyze_sun_transit_period.py --input-max-points 1000 --output-resolution-factor 20
   ```

### Benefits
1. **Unified Interface**
   - Consistent parameter handling across analyzers
   - Clear separation between input reduction and output enhancement
   - Easy to extend with new sampling strategies

2. **Performance Control**
   - Input downsampling for long time series
   - Adjustable resolution for output spectrum
   - Memory efficient processing

3. **Flexibility**
   - Independent control of input and output sampling
   - Optional downsampling (only when needed)
   - Configurable resolution enhancement

## Algorithm Improvements

### FFT Analyzer
- Zero-padding for resolution enhancement
- Automatic frequency range selection
- Peak detection with adjustable parameters

### MUSIC Analyzer
- Vectorized correlation matrix computation
- Efficient eigendecomposition
- High-resolution frequency grid
- Adjustable number of signal components

## Implementation Priorities

1. [x] Unified sampling control system
2. [x] FFT analyzer improvements
3. [x] MUSIC analyzer optimizations
4. [x] Command-line interface updates
5. [ ] Additional sampling strategies
6. [ ] Performance benchmarking

## Usage Examples

### Basic FFT Analysis
```bash
analyze_sun_transit_period.py \
    --ranges 2020-01-01:2023-12-31 \
    --method fft \
    --output-resolution-factor 4
```

### High-Resolution MUSIC Analysis
```bash
analyze_sun_transit_period.py \
    --ranges 2020-01-01:2023-12-31 \
    --method music \
    --output-resolution-factor 10 \
    --n-components 3
```

### Long Time Series Analysis
```bash
analyze_sun_transit_period.py \
    --ranges 2015-01-01:2025-01-01 \
    --method music \
    --input-max-points 1000 \
    --output-resolution-factor 20 \
    --n-components 3
```

## Future Improvements

1. **Additional Sampling Strategies**
   - Adaptive downsampling based on signal characteristics
   - Non-uniform sampling for varying time scales
   - Windowed analysis for long time series

2. **Performance Optimization**
   - Parallel processing for spectrum computation
   - GPU acceleration for large datasets
   - Memory-efficient algorithms for very long time series

3. **Analysis Enhancements**
   - Automatic parameter selection
   - Confidence intervals for detected periods
   - Multi-resolution analysis 