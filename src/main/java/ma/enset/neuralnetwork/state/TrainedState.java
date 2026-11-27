package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public class TrainedState implements NetworkState {
 public String name(){return "Trained";}
 public double[] predict(NeuralNetwork n,double[] x){return n.forward(x);}
 public void train(NeuralNetwork n){n.setState(new TrainingState());n.completeTraining();}
}
