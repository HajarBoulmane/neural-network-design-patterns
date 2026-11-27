package ma.enset.neuralnetwork.model;
public class Connection {
 private final Neuron source,destination; private double weight;
 public Connection(Neuron s,Neuron d,double w){source=s;destination=d;setWeight(w);}
 public Neuron getSource(){return source;} public Neuron getDestination(){return destination;}
 public double getWeight(){return weight;}
 public void setWeight(double w){if(!Double.isFinite(w))throw new IllegalArgumentException("Invalid weight");weight=w;}
}
