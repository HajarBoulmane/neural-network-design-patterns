package ma.enset.neuralnetwork.state;
import ma.enset.neuralnetwork.model.NeuralNetwork;
public interface NetworkState {
 String name();
 default void train(NeuralNetwork n){throw new IllegalStateException("train not allowed in "+name());}
 default double[] predict(NeuralNetwork n,double[] x){throw new IllegalStateException("Prediction requires Trained state");}
 default void fit(NeuralNetwork n){throw new IllegalStateException("fit not allowed in "+name());}
}
