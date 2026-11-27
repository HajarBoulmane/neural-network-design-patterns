package ma.enset.neuralnetwork.builder;
import ma.enset.neuralnetwork.model.*;
import java.util.*;
public class NeuralNetworkBuilder {
 private final List<Layer> layers=new ArrayList<>();
 public NeuralNetworkBuilder addLayer(Layer l){layers.add(Objects.requireNonNull(l));return this;}
 public NeuralNetwork build(){NeuralNetwork n=new NeuralNetwork();layers.forEach(n::addLayer);n.validateArchitecture();return n;}
}
