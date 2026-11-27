package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public class ConstructionState implements NetworkState {
 public String name(){return "Construction";}
 public void fit(NeuralNetwork n){n.validateArchitecture();}
 public void train(NeuralNetwork n){n.setState(new TrainingState());n.completeTraining();}
}
