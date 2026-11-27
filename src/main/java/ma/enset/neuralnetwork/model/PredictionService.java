package ma.enset.neuralnetwork.model;
import ma.enset.neuralnetwork.aspect.RequiresTrainedNetwork;
import org.springframework.stereotype.Service;
@Service
public class PredictionService {
 @RequiresTrainedNetwork public double[] predict(NeuralNetwork n,double[] input){return n.predict(input);}
}
